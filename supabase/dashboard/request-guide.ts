// Supabase panelinden (Edge Functions → Deploy a new function → Via Editor)
// yapıştırmak için tek dosyalık sürüm. Fonksiyon adı: request-guide
// Ayarlar: "Verify JWT with legacy secret" KAPALI olmalı (ziyaretçiler giriş yapmadan kullanır).
// Kaynak: supabase/functions/request-guide/index.ts + _shared/common.ts

import { createClient } from "npm:@supabase/supabase-js@2.49.1";

/** Service role istemcisi — RLS'i aşar, yalnızca sunucuda kullanılır. */
export const admin = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  { auth: { persistSession: false } },
);

export const corsHeaders = {
  "Access-Control-Allow-Origin": Deno.env.get("SITE_URL") ?? "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

export function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
const clean = (v: unknown, max = 80) =>
  typeof v === "string" ? v.replace(/\s+/g, " ").trim().slice(0, max) : "";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const body = await req.json().catch(() => ({}));

  // Bot tuzağı: gizli alan doluysa sessizce başarılı gibi davran.
  if (clean(body.website)) return json({ url: Deno.env.get("SITE_URL") ?? "/" });

  const slug = clean(body.slug, 120);
  const first = clean(body.first_name);
  const last = clean(body.last_name);
  const email = clean(body.email, 254).toLowerCase();
  if (!first || !last) return json({ error: "missing_name" }, 400);
  if (!EMAIL.test(email)) return json({ error: "invalid_email" }, 400);
  if (body.kvkk_consent !== true) return json({ error: "consent_required" }, 400);

  const { data: guide, error: guideError } = await admin
    .from("guides")
    .select("slug, title, storage_path, active")
    .eq("slug", slug)
    .maybeSingle();
  if (guideError) {
    console.error(guideError);
    return json({ error: "db_error", detail: guideError.message }, 500);
  }
  if (!guide || !guide.active) return json({ error: "guide_not_found" }, 404);
  if (!guide.storage_path) return json({ error: "guide_not_ready" }, 503);

  // Basit kötüye kullanım sınırı: aynı e-posta 1 dakikada bir.
  const { data: recent } = await admin
    .from("leads")
    .select("last_requested_at")
    .eq("guide_slug", slug)
    .eq("email", email)
    .maybeSingle();
  if (recent && Date.now() - new Date(recent.last_requested_at).getTime() < 60_000) {
    // Yine de bağlantıyı ver; sadece kaydı tekrar güncelleme.
  } else {
    const { error } = await admin.rpc("upsert_lead", {
      p_slug: slug,
      p_first: first,
      p_last: last,
      p_email: email,
      p_marketing: body.marketing_consent === true,
    });
    if (error) {
      console.error(error);
      return json({ error: "save_failed", detail: error.message }, 500);
    }
  }

  const { data: signed, error: signError } = await admin.storage
    .from("guides")
    .createSignedUrl(guide.storage_path, 60 * 60 * 24);
  if (signError || !signed) {
    console.error(signError);
    return json({ error: "link_failed", detail: signError?.message }, 500);
  }
  return json({ url: signed.signedUrl });
});
