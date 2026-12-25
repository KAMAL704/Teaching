import {
  createClient,
  type SupabaseClient,
} from "https://esm.sh/@supabase/supabase-js@2.49.1";
import { errorResponse } from "./cors.ts";

export type UserRole = "student" | "teacher" | "admin";

export interface AuthenticatedAdmin {
  userId: string;
  email: string;
  adminClient: SupabaseClient;
}

export function createServiceClient(): SupabaseClient {
  const url = Deno.env.get("SUPABASE_URL");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !serviceKey) {
    throw new Error("Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY");
  }
  return createClient(url, serviceKey, {
    auth: {
      persistSession: false,
      autoRefreshToken: false,
    },
  });
}

export async function requireActiveAdmin(
  req: Request,
): Promise<{ ok: true; ctx: AuthenticatedAdmin } | { ok: false; response: Response }> {
  const authHeader = req.headers.get("Authorization");
  if (!authHeader?.startsWith("Bearer ")) {
    return {
      ok: false,
      response: errorResponse(
        "UNAUTHENTICATED",
        "Missing or invalid Authorization header.",
        401,
      ),
    };
  }

  const url = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  if (!url || !anonKey) {
    return {
      ok: false,
      response: errorResponse(
        "SERVER_MISCONFIGURED",
        "Server authentication configuration is incomplete.",
        500,
      ),
    };
  }

  const userClient = createClient(url, anonKey, {
    global: { headers: { Authorization: authHeader } },
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const {
    data: { user },
    error: authError,
  } = await userClient.auth.getUser();

  if (authError || !user) {
    return {
      ok: false,
      response: errorResponse(
        "UNAUTHENTICATED",
        "Invalid or expired session token.",
        401,
      ),
    };
  }

  const adminClient = createServiceClient();
  const { data: profile, error: profileError } = await adminClient
    .from("profiles")
    .select("id, email, role, is_active, deleted_at")
    .eq("id", user.id)
    .maybeSingle();

  if (profileError || !profile) {
    return {
      ok: false,
      response: errorResponse("FORBIDDEN", "Caller profile not found.", 403),
    };
  }

  if (!profile.is_active || profile.deleted_at !== null) {
    return {
      ok: false,
      response: errorResponse(
        "ACCOUNT_SUSPENDED",
        "Your account is inactive or suspended.",
        403,
      ),
    };
  }

  if (profile.role !== "admin") {
    return {
      ok: false,
      response: errorResponse(
        "FORBIDDEN",
        "Admin privileges are required for this operation.",
        403,
      ),
    };
  }

  return {
    ok: true,
    ctx: {
      userId: profile.id,
      email: profile.email,
      adminClient,
    },
  };
}

export async function writeAuditLog(
  adminClient: SupabaseClient,
  entry: {
    actorId: string;
    action: string;
    tableName: string;
    recordId: string;
    oldData?: Record<string, unknown> | null;
    newData?: Record<string, unknown> | null;
    req?: Request;
  },
): Promise<void> {
  const ip =
    entry.req?.headers.get("x-forwarded-for")?.split(",")[0]?.trim() ?? null;
  const userAgent = entry.req?.headers.get("user-agent") ?? null;

  await adminClient.from("audit_logs").insert({
    actor_id: entry.actorId,
    action: entry.action,
    table_name: entry.tableName,
    record_id: entry.recordId,
    old_data: entry.oldData ?? null,
    new_data: entry.newData ?? null,
    ip_address: ip,
    user_agent: userAgent,
  });
}

export function isValidUuid(value: unknown): value is string {
  return (
    typeof value === "string" &&
    /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i
      .test(value)
  );
}

export function isValidRole(value: unknown): value is UserRole {
  return value === "student" || value === "teacher" || value === "admin";
}

