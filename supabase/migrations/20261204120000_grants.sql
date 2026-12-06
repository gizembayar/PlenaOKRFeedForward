-- NOT DUL, BUT COOL. — Tablo yetkileri
-- Bazı Supabase projelerinde SQL ile oluşturulan tablolara `anon` ve
-- `authenticated` rolleri otomatik yetki almaz; site profil, eğitim ve
-- rehber verisini okuyamaz ("permission denied"). Satır bazlı erişimi
-- RLS politikaları zaten sınırlar; burada yalnızca tablo yetkileri verilir.
-- Birden fazla kez çalıştırmak güvenlidir.

grant usage on schema public to anon, authenticated;

-- Profil: okuma + yalnızca izinli sütunları güncelleme
grant select on public.profiles to authenticated;
grant update (display_name, life_profile, saved_ids, done_ids) on public.profiles to authenticated;

-- Katalog: herkes okur, yönetici yazar (RLS: is_admin)
grant select on public.courses, public.lessons, public.guides, public.site_settings to anon, authenticated;
grant insert, update, delete on public.courses, public.lessons, public.guides, public.site_settings to authenticated;

-- Kullanıcıya ait kayıtlar
grant select on public.enrollments to authenticated;
grant select, insert, update, delete on public.lesson_progress to authenticated;

-- Rehber talepleri: yalnızca yönetici okur/siler (RLS)
grant select, delete on public.leads to authenticated;

-- RLS'de kullanılan yardımcı fonksiyonlar
grant execute on function public.is_admin() to anon, authenticated;
grant execute on function public.has_course_access(uuid) to anon, authenticated;
grant execute on function public.tier_rank(text) to anon, authenticated;

-- Fonksiyonların kullandığı service_role için de (yeni projelerde gerekebilir)
grant usage on schema public to service_role;
grant all on all tables in schema public to service_role;
grant all on all sequences in schema public to service_role;
grant execute on all functions in schema public to service_role;
