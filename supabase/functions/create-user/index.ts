import { corsHeaders, errorResponse, jsonResponse } from "../_shared/cors.ts";
import {
  isValidRole,
  requireActiveAdmin,
  type UserRole,
  writeAuditLog,
} from "../_shared/supabase.ts";

interface CreateUserPayload {
  email?: unknown;
  password?: unknown;
  fullName?: unknown;
  phone?: unknown;
  role?: unknown;
  guardianName?: unknown;
  guardianPhone?: unknown;
  academicSession?: unknown;
  qualification?: unknown;
  specialization?: unknown;
}

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const PHONE_RE = /^\+?[0-9]{7,15}$/;

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return errorResponse("METHOD_NOT_ALLOWED", "Use POST for this endpoint.", 405);
  }

  const auth = await requireActiveAdmin(req);
  if (!auth.ok) return auth.response;

  let payload: CreateUserPayload;
  try {
    payload = await req.json();
  } catch {
    return errorResponse("INVALID_JSON", "Request body must be valid JSON.", 400);
  }

  const email = typeof payload.email === "string"
    ? payload.email.trim().toLowerCase()
    : "";
  const password = typeof payload.password === "string" ? payload.password : "";
  const fullName = typeof payload.fullName === "string"
    ? payload.fullName.trim()
    : "";
  const phone = typeof payload.phone === "string" && payload.phone.trim() !== ""
    ? payload.phone.trim()
    : null;
  const role: UserRole | null = isValidRole(payload.role) ? payload.role : null;

  if (!EMAIL_RE.test(email)) {
    return errorResponse("VALIDATION_ERROR", "A valid email address is required.", 400);
  }
  if (password.length < 8) {
    return errorResponse(
      "VALIDATION_ERROR",
      "Temporary password must be at least 8 characters.",
      400,
    );
  }
  if (fullName.length < 2 || fullName.length > 120) {
    return errorResponse(
      "VALIDATION_ERROR",
      "Full name must be between 2 and 120 characters.",
      400,
    );
  }
  if (phone !== null && !PHONE_RE.test(phone)) {
    return errorResponse("VALIDATION_ERROR", "Phone number format is invalid.", 400);
  }
  if (!role) {
    return errorResponse(
      "VALIDATION_ERROR",
      "Role must be one of: student, teacher, admin.",
      400,
    );
  }

  const { adminClient, userId: actorId } = auth.ctx;

  // Step 1: Create auth user (trigger provisions profiles + student_profiles as 'student').
  const { data: created, error: createError } = await adminClient.auth.admin
    .createUser({
      email,
      password,
      email_confirm: true,
      user_metadata: {
        full_name: fullName,
        ...(phone ? { phone } : {}),
      },
    });

  if (createError || !created.user) {
    return errorResponse(
      "CREATE_USER_FAILED",
      createError?.message ?? "Failed to create authentication account.",
      409,
    );
  }

  const newUserId = created.user.id;

  try {
    // Step 2: Apply trusted server-side role & profile details.
    const { error: updateProfileError } = await adminClient
      .from("profiles")
      .update({
        full_name: fullName,
        phone,
        role,
        is_active: true,
      })
      .eq("id", newUserId);

    if (updateProfileError) {
      throw new Error(`Failed to update profile: ${updateProfileError.message}`);
    }

    // Step 3: Provision role-specific extension table.
    let roleCode: string | null = null;
    if (role === "student") {
      const guardianName = typeof payload.guardianName === "string"
        ? payload.guardianName.trim() || null
        : null;
      const guardianPhone = typeof payload.guardianPhone === "string"
        ? payload.guardianPhone.trim() || null
        : null;
      const academicSession = typeof payload.academicSession === "string"
        ? payload.academicSession.trim() || null
        : null;

      if (guardianPhone && !PHONE_RE.test(guardianPhone)) {
        throw new Error("Guardian phone number format is invalid.");
      }

      const { data: sp, error: spError } = await adminClient
        .from("student_profiles")
        .update({
          guardian_name: guardianName,
          guardian_phone: guardianPhone,
          ...(academicSession ? { academic_session: academicSession } : {}),
        })
        .eq("user_id", newUserId)
        .select("student_code")
        .single();

      if (spError) {
        throw new Error(`Failed to update student profile: ${spError.message}`);
      }
      roleCode = sp.student_code;
    } else if (role === "teacher") {
      const qualification = typeof payload.qualification === "string"
        ? payload.qualification.trim() || null
        : null;
      const specialization = typeof payload.specialization === "string"
        ? payload.specialization.trim() || null
        : null;

      const employeeCode = `TCH-${new Date().getUTCFullYear()}-${
        crypto.randomUUID().slice(0, 6).toUpperCase()
      }`;

      const { error: tpError } = await adminClient
        .from("teacher_profiles")
        .upsert({
          user_id: newUserId,
          employee_code: employeeCode,
          qualification,
          specialization,
        });

      if (tpError) {
        throw new Error(`Failed to create teacher profile: ${tpError.message}`);
      }

      // Remove default student extension row created by signup trigger.
      await adminClient.from("student_profiles").delete().eq("user_id", newUserId);
      roleCode = employeeCode;
    } else if (role === "admin") {
      await adminClient.from("student_profiles").delete().eq("user_id", newUserId);
    }

    await writeAuditLog(adminClient, {
      actorId,
      action: "admin.user_created",
      tableName: "profiles",
      recordId: newUserId,
      newData: { email, full_name: fullName, role, role_code: roleCode },
      req,
    });

    return jsonResponse(
      {
        ok: true,
        data: {
          id: newUserId,
          email,
          fullName,
          role,
          roleCode,
          isActive: true,
        },
      },
      201,
    );
  } catch (err) {
    // Roll back auth user so no orphan account remains.
    await adminClient.auth.admin.deleteUser(newUserId);
    return errorResponse(
      "PROVISIONING_FAILED",
      err instanceof Error ? err.message : "Failed to provision user profile.",
      500,
    );
  }
});

