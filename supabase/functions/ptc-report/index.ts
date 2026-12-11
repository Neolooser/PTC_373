import { createClient } from "npm:@supabase/supabase-js@2";

function json(status: number, error?: string) {
  return Response.json(error ? { error } : { ok: true }, { status });
}

Deno.serve(async (request) => {
  if (request.method !== "POST") return json(405, "method_not_allowed");
  const authorization = request.headers.get("Authorization");
  if (!authorization?.startsWith("Bearer ")) {
    return json(401, "unauthenticated");
  }

  const url = Deno.env.get("SUPABASE_URL");
  const key = Deno.env.get("SUPABASE_ANON_KEY");
  const token = Deno.env.get("PTC_REPORT_GITHUB_TOKEN");
  const repository = Deno.env.get("PTC_REPORT_GITHUB_REPOSITORY");
  if (!url || !key || !token || !repository?.match(/^[\w.-]+\/[\w.-]+$/)) {
    return json(503, "not_configured");
  }

  const supabase = createClient(url, key, {
    global: { headers: { Authorization: authorization } },
    auth: { persistSession: false },
  });
  const jwt = authorization.slice("Bearer ".length);
  const { data: { user }, error: identityError } = await supabase.auth.getUser(jwt);
  if (identityError || !user) return json(401, "unauthenticated");

  let input: unknown;
  try {
    const raw = await request.text();
    if (raw.length > 4096) return json(413, "body_too_large");
    input = JSON.parse(raw);
  } catch {
    return json(400, "invalid_body");
  }
  if (typeof input !== "object" || input === null || !("description" in input) ||
      typeof input.description !== "string") {
    return json(400, "invalid_description");
  }
  const description = input.description.trim();
  if (description.length === 0 || description.length > 500) {
    return json(400, "invalid_description");
  }

  const { data: profile, error: profileError } = await supabase.rpc("ptc_mobile_profile");
  if (profileError || !Array.isArray(profile) || profile.length !== 1) {
    return json(403, "forbidden");
  }
  const { data: allowed, error: rateError } = await supabase.rpc("ptc_mobile_claim_report");
  if (rateError) return json(503, "unavailable");
  if (!allowed) return json(429, "try_later");

  try {
    const base = `https://api.github.com/repos/${repository}`;
    const headers = {
      Accept: "application/vnd.github+json",
      Authorization: `Bearer ${token}`,
      "Content-Type": "application/json",
    };
    const metadata = await fetch(base, { headers, signal: AbortSignal.timeout(6000) });
    if (!metadata.ok || (await metadata.json()).private !== true) {
      return json(503, "destination_unavailable");
    }
    const result = await fetch(`${base}/issues`, {
      method: "POST",
      headers,
      body: JSON.stringify({ title: "Signalement PTC 373", body: description }),
      signal: AbortSignal.timeout(6000),
    });
    return result.status === 201 ? json(201) : json(502, "delivery_failed");
  } catch {
    return json(502, "delivery_failed");
  }
});
