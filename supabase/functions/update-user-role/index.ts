import { corsHeaders, errorResponse, jsonResponse } from "../_shared/cors.ts";
import {
  isValidRole,
  isValidUuid,
  requireActiveAdmin,
  writeAuditLog,
} from "../_shared/supabase.ts";

interface UpdateRolePayload {
  userId?: unknown;
  role?: unknown;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return errorResponse("METHOD_NOT_ALLOWED", "Use POST for this endpoint.", 405);
  }

  const auth = await requireActiveAdmin(req);
  if (!auth.ok) return auth.response;

  let payload: UpdateRolePayload;
  try {
    payload = await req.json();
  } catch {
    return errorResponse("INVALID_JSON", "Request body must be valid JSON.", 400);
  }

  if (!isValidUuid(payload.userId)) {
    return errorResponse("VALIDATION_ERROR", "Valid userId (UUID) is required.", 400);
  }
  if (!isValidRole(payload.role)) {
    return errorResponse(
      "VALIDATION_ERROR",
      "Role must be one of: student, teacher, admin.",
      400,
    );
  }

  const targetUserId = payload.userId;
  const newRole = payload.role;
  const { adminClient, userId: actorId } = auth.ctx;

  if (targetUserId === actorId) {
    return errorResponse(
      "SELF_ROLE_CHANGE_FORBIDDEN",
      "Admins cannot change their own role.",
      400,
    );
  }

  const { data: existing, error: fetchError } = await adminClient
    .from("profiles")
    .select("id, role, email, is_active, deleted_at")
    .eq("id", targetUserId)
    .maybeSingle();

  if (fetchError || !existing) {
    return errorResponse("NOT_FOUND", "Target user profile not found.", 404);
  }

  if (existing.role === newRole) {
    return jsonResponse({
      ok: true,
      data: { userId: targetUserId, role: newRole, unchanged: true },
    });
  }

  const { error: updateError } = await adminClient
    .from("profiles")
    .update({ role: newRole })
    .eq("id", targetUserId);

  if (updateError) {
    return errorResponse("UPDATE_FAILED", updateError.message, 500);
  }

  // Ensure matching role-specific extension row exists without losing history.
  if (newRole === "student") {
    const code = `STU-${new Date().getUTCFullYear()}-${
      crypto.randomUUID().slice(0, 6).toUpperCase()
    }`;
    await adminClient.from("student_profiles").upsert(
      { user_id: targetUserId, student_code: code },
      { onConflict: "user_id", ignoreDuplicates: true },
    );
  } else if (newRole === "teacher") {
    const code = `TCH-${new Date().getUTCFullYear()}-${
      crypto.randomUUID().slice(0, 6).toUpperCase()
    }`;
    await adminClient.from("teacher_profiles").upsert(
      { user_id: targetUserId, employee_code: code },
      { onConflict: "user_id", ignoreDuplicates: true },
    );
  }

  await writeAuditLog(adminClient, {
    actorId,
    action: "admin.role_updated",
    tableName: "profiles",
    recordId: targetUserId,
    oldData: { role: existing.role },
    newData: { role: newRole },
    req,
  });

  return jsonResponse({
    ok: true,
    data: {
      userId: targetUserId,
      previousRole: existing.role,
      role: newRole,
    },
  });
});

