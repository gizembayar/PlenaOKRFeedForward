// POST { course_id, success_url, cancel_url } → { url }
// Tek seferlik eğitim satın alma (Stripe Checkout, mode=payment).
// Fiyat veritabanından okunur; istemciden gelen fiyata asla güvenilmez.
import { admin, corsHeaders, ensureCustomer, json, requireUser, safeUrl, stripe } from "../_shared/stripe.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const user = await requireUser(req);
  if (!user) return json({ error: "unauthorized" }, 401);

  const body = await req.json().catch(() => ({}));
  const courseId = body.course_id as string | undefined;
  if (!courseId) return json({ error: "missing_course" }, 400);

  const { data: course } = await admin
    .from("courses")
    .select("id, slug, title, subtitle, price_try, published, cover_url")
    .eq("id", courseId)
    .single();
  if (!course || !course.published) return json({ error: "course_not_found" }, 404);
  if (course.price_try <= 0) return json({ error: "course_is_free" }, 400);

  const { data: existing } = await admin
    .from("enrollments")
    .select("course_id")
    .eq("user_id", user.id)
    .eq("course_id", courseId)
    .maybeSingle();
  if (existing) return json({ error: "already_enrolled" }, 409);

  const customer = await ensureCustomer(user.id, user.email);
  const session = await stripe.checkout.sessions.create({
    mode: "payment",
    customer,
    client_reference_id: user.id,
    locale: "tr",
    billing_address_collection: "required",
    allow_promotion_codes: true,
    invoice_creation: { enabled: true },
    line_items: [{
      quantity: 1,
      price_data: {
        currency: "try",
        unit_amount: course.price_try * 100,
        product_data: {
          name: course.title,
          description: course.subtitle || undefined,
          images: course.cover_url ? [course.cover_url] : undefined,
          metadata: { course_id: course.id },
        },
      },
    }],
    metadata: { kind: "course", course_id: course.id, supabase_user_id: user.id },
    payment_intent_data: { metadata: { kind: "course", course_id: course.id, supabase_user_id: user.id } },
    success_url: safeUrl(body.success_url, `/egitim/${course.slug}?durum=basarili`),
    cancel_url: safeUrl(body.cancel_url, `/egitim/${course.slug}?durum=iptal`),
  });

  return json({ url: session.url });
});
