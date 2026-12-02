-- NOT DUL, BUT COOL. — Eğitim platformu (LMS)
-- Eğitimler, dersler, satın almalar, ilerleme, korumalı video/PDF depolama
-- ve ana sayfa ayarları.

-- ── Yönetici yetkisi ──────────────────────────────────────────────────────
-- is_admin istemciden değiştirilemez (profiles için sütun bazlı UPDATE yetkisi
-- yalnızca display_name, life_profile, saved_ids, done_ids sütunlarında var).
alter table public.profiles add column if not exists is_admin boolean not null default false;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce((select is_admin from public.profiles where id = auth.uid()), false);
$$;

create or replace function public.tier_rank(t text)
returns int language sql immutable as $$
  select case t when 'icon' then 2 when 'cool' then 1 else 0 end;
$$;

-- ── Tablolar ──────────────────────────────────────────────────────────────
create table if not exists public.courses (
  id               uuid primary key default gen_random_uuid(),
  slug             text not null unique,
  title            text not null,
  subtitle         text not null default '',
  description      text not null default '',
  area             text not null default 'me',
  price_try        integer not null default 0 check (price_try >= 0),
  included_in_tier text check (included_in_tier in ('cool', 'icon')),
  cover_url        text,
  instructor       text,
  outcomes         text[] not null default '{}',
  published        boolean not null default false,
  sort_order       integer not null default 0,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

create table if not exists public.lessons (
  id               uuid primary key default gen_random_uuid(),
  course_id        uuid not null references public.courses (id) on delete cascade,
  position         integer not null default 0,
  title            text not null,
  kind             text not null default 'video' check (kind in ('video', 'pdf')),
  description      text,
  duration_minutes integer,
  storage_path     text,
  is_preview       boolean not null default false,
  created_at       timestamptz not null default now()
);
create index if not exists lessons_course_idx on public.lessons (course_id, position);

create table if not exists public.enrollments (
  user_id           uuid not null references auth.users (id) on delete cascade,
  course_id         uuid not null references public.courses (id) on delete cascade,
  source            text not null default 'purchase',
  amount_try        integer,
  stripe_session_id text unique,
  created_at        timestamptz not null default now(),
  primary key (user_id, course_id)
);

create table if not exists public.lesson_progress (
  user_id      uuid not null references auth.users (id) on delete cascade,
  lesson_id    uuid not null references public.lessons (id) on delete cascade,
  completed_at timestamptz not null default now(),
  primary key (user_id, lesson_id)
);

create table if not exists public.site_settings (
  key        text primary key,
  value      text,
  updated_at timestamptz not null default now()
);

create trigger courses_touch before update on public.courses
  for each row execute function public.touch_updated_at();

-- ── Erişim kontrolü ───────────────────────────────────────────────────────
-- Eğitimin tamamına erişim: yönetici, ücretsiz eğitim, satın alma ya da üyelik kapsamı.
create or replace function public.has_course_access(cid uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select
    public.is_admin()
    or exists (
      select 1 from public.courses c
      where c.id = cid and c.published and (
        c.price_try = 0
        or exists (select 1 from public.enrollments e where e.course_id = cid and e.user_id = auth.uid())
        or (
          c.included_in_tier is not null
          and public.tier_rank((select tier from public.profiles where id = auth.uid()))
              >= public.tier_rank(c.included_in_tier)
        )
      )
    );
$$;

-- ── RLS ───────────────────────────────────────────────────────────────────
alter table public.courses enable row level security;
alter table public.lessons enable row level security;
alter table public.enrollments enable row level security;
alter table public.lesson_progress enable row level security;
alter table public.site_settings enable row level security;

-- Yayındaki eğitimleri ve ders başlıklarını herkes görür (katalog / içerik listesi).
create policy "courses: yayındakileri oku" on public.courses
  for select using (published or public.is_admin());
create policy "courses: yönetici yazar" on public.courses
  for all using (public.is_admin()) with check (public.is_admin());

create policy "lessons: yayındaki eğitimin derslerini oku" on public.lessons
  for select using (
    public.is_admin()
    or exists (select 1 from public.courses c where c.id = course_id and c.published)
  );
create policy "lessons: yönetici yazar" on public.lessons
  for all using (public.is_admin()) with check (public.is_admin());

-- Satın almaları yalnızca stripe-webhook (service role) yazar.
create policy "enrollments: kendi kaydını oku" on public.enrollments
  for select using (auth.uid() = user_id or public.is_admin());

create policy "progress: kendi ilerlemen" on public.lesson_progress
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "site_settings: herkes okur" on public.site_settings
  for select using (true);
create policy "site_settings: yönetici yazar" on public.site_settings
  for all using (public.is_admin()) with check (public.is_admin());

-- ── Depolama ──────────────────────────────────────────────────────────────
--  course-media  : özel (video/PDF). İmzalı URL yalnızca erişimi olana üretilir.
--  course-covers : herkese açık kapak görselleri.
--  site          : herkese açık site medyası (ana sayfa videosu).
-- file_size_limit: ücretsiz planda proje sınırı 50 MB'tır; Pro'da artırılabilir.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
  ('course-media', 'course-media', false, null,
     array['video/mp4', 'video/quicktime', 'video/webm', 'video/x-m4v', 'application/pdf']),
  ('course-covers', 'course-covers', true, 5242880, array['image/jpeg', 'image/png', 'image/webp']),
  ('site', 'site', true, null, array['video/mp4', 'video/webm', 'image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

-- Ders dosyası okuma: önizleme dersi ya da eğitime erişimi olan kullanıcı.
create policy "course-media: erişimi olan okur" on storage.objects
  for select using (
    bucket_id = 'course-media' and exists (
      select 1 from public.lessons l
      where l.storage_path = storage.objects.name
        and (l.is_preview or public.has_course_access(l.course_id))
    )
  );

create policy "course-media: yönetici yükler" on storage.objects
  for insert with check (bucket_id in ('course-media', 'course-covers', 'site') and public.is_admin());
create policy "course-media: yönetici günceller" on storage.objects
  for update using (bucket_id in ('course-media', 'course-covers', 'site') and public.is_admin());
create policy "course-media: yönetici siler" on storage.objects
  for delete using (bucket_id in ('course-media', 'course-covers', 'site') and public.is_admin());
