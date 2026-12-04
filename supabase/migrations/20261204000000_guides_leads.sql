-- NOT DUL, BUT COOL. — Ücretsiz rehberler ve rehber talepleri (lead)
-- Ziyaretçi ad, soyad ve e-postasını bırakır; `request-guide` fonksiyonu
-- talebi kaydeder ve PDF için 24 saatlik imzalı bağlantı döner.

create table if not exists public.guides (
  slug         text primary key,
  title        text not null,
  storage_path text,
  active       boolean not null default true,
  created_at   timestamptz not null default now()
);

insert into public.guides (slug, title)
values ('kendime-bir-hayat-borcluyum', 'Kendime Bir Hayat Borçluyum.')
on conflict (slug) do nothing;

create table if not exists public.leads (
  id                uuid primary key default gen_random_uuid(),
  guide_slug        text not null references public.guides (slug) on delete cascade,
  first_name        text not null check (char_length(first_name) between 1 and 80),
  last_name         text not null check (char_length(last_name) between 1 and 80),
  email             text not null check (char_length(email) <= 254),
  kvkk_consent      boolean not null check (kvkk_consent),
  marketing_consent boolean not null default false,
  request_count     integer not null default 1,
  created_at        timestamptz not null default now(),
  last_requested_at timestamptz not null default now(),
  unique (guide_slug, email)
);
create index if not exists leads_created_idx on public.leads (created_at desc);

alter table public.guides enable row level security;
alter table public.leads enable row level security;

-- Rehber bilgisini herkes görebilir; değiştirmek yalnızca yönetici.
create policy "guides: herkes okur" on public.guides for select using (true);
create policy "guides: yönetici yazar" on public.guides
  for all using (public.is_admin()) with check (public.is_admin());

-- Talepleri yalnızca yönetici görür/siler. Ekleme yalnızca fonksiyon (service role) ile.
create policy "leads: yönetici okur" on public.leads for select using (public.is_admin());
create policy "leads: yönetici siler" on public.leads for delete using (public.is_admin());

-- Özel depo: PDF'e yalnızca fonksiyonun ürettiği imzalı bağlantıyla erişilir.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('guides', 'guides', false, 52428800, array['application/pdf'])
on conflict (id) do nothing;

create policy "guides bucket: yönetici okur" on storage.objects
  for select using (bucket_id = 'guides' and public.is_admin());
create policy "guides bucket: yönetici yükler" on storage.objects
  for insert with check (bucket_id = 'guides' and public.is_admin());
create policy "guides bucket: yönetici günceller" on storage.objects
  for update using (bucket_id = 'guides' and public.is_admin());
create policy "guides bucket: yönetici siler" on storage.objects
  for delete using (bucket_id = 'guides' and public.is_admin());

-- Aynı e-posta tekrar isterse: kaydı güncelle, sayacı artır (fonksiyon çağırır).
create or replace function public.upsert_lead(
  p_slug text, p_first text, p_last text, p_email text, p_marketing boolean
) returns void language sql security definer set search_path = public as $$
  insert into public.leads (guide_slug, first_name, last_name, email, kvkk_consent, marketing_consent)
  values (p_slug, p_first, p_last, lower(p_email), true, p_marketing)
  on conflict (guide_slug, email) do update set
    first_name        = excluded.first_name,
    last_name         = excluded.last_name,
    marketing_consent = public.leads.marketing_consent or excluded.marketing_consent,
    request_count     = public.leads.request_count + 1,
    last_requested_at = now();
$$;
revoke execute on function public.upsert_lead(text, text, text, text, boolean) from public, anon, authenticated;
