import { corsHeaders, errorResponse, jsonResponse } from "../_shared/cors.ts";
import {
  isValidUuid,
  requireActiveAdmin,
  writeAuditLog,
} from "../_shared/supabase.ts";

interface DeactivatePayload {
  userId?: unknown;
  isActive?: unknown;
  reason?: unknown;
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

  let payload: DeactivatePayload;
  try {
    payload = await req.json();
  } catch {
    return errorResponse("INVALID_JSON", "Request body must be valid JSON.", 400);
  }

  if (!isValidUuid(payload.userId)) {
    return errorResponse("VALIDATION_ERROR", "Valid userId (UUID) is required.", 400);
  }
  const targetUserId = payload.userId;
  const isActive = typeof payload.isActive === "boolean"
    ? payload.isActive
    : false;
  const reason = typeof payload.reason === "string"
    ? payload.reason.trim().slice(0, 300)
    : null;

  const { adminClient, userId: actorId } = auth.ctx;

  if (targetUserId === actorId && !isActive) {
    return errorResponse(
      "SELF_DEACTIVATION_FORBIDDEN",
      "Admins cannot deactivate their own account.",
      400,
    );
  }

  const { data: existing, error: fetchError } = await adminClient
    .from("profiles")
    .select("id, role, is_active")
    .eq("id", targetUserId)
    .maybeSingle();

  if (fetchError || !existing) {
    return errorResponse("NOT_FOUND", "Target user profile not found.", 404);
  }

  const { error: updateError } = await adminClient
    .from("profiles")
    .update({ is_active: isActive })
    .eq("id", targetUserId);

  if (updateError) {
    return errorResponse("UPDATE_FAILED", updateError.message, 500);
  }

  // Sync Supabase Auth ban state so suspended users cannot refresh tokens indefinitely.
  const { error: banError } = await adminClient.auth.admin.updateUserById(
    targetUserId,
    { ban_duration: isActive ? "none" : "876000h" },
  );

  if (banError) {
    // Revert profile status to keep state consistent.
    await adminClient
      .from("profiles")
      .update({ is_active: existing.is_active })
      .eq("id", targetUserId);

    return errorResponse(
      "AUTH_SYNC_FAILED",
      `Failed to sync auth account status: ${banError.message}`,
      500,
    );
  }

  await writeAuditLog(adminClient, {
    actorId,
    action: isActive ? "admin.user_activated" : "admin.user_deactivated",
    tableName: "profiles",
    recordId: targetUserId,
    oldData: { is_active: existing.is_active },
    newData: { is_active: isActive, ...(reason ? { reason } : {}) },
    req,
  });

  return jsonResponse({
    ok: true,
    data: {
      userId: targetUserId,
      isActive,
      previousIsActive: existing.is_active,
    },
  });
});

