import sys, uuid, json
sys.path.insert(0, sys.argv[1])
from courses import COURSES
NS = uuid.UUID('6f1c2b1e-3d4a-4c5b-9e8f-0a1b2c3d4e5f')
cid = lambda slug: str(uuid.uuid5(NS, 'course:' + slug))
lid = lambda slug, i: str(uuid.uuid5(NS, f'lesson:{slug}:{i}'))
def dq(s):  # Dart single-quoted string
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$').replace('\n', '\\n') + "'"
def sq(s):  # SQL literal
    return 'null' if s is None else "'" + s.replace("'", "''") + "'"

# ---- Dart ----
d = ["// OTOMATİK ÜRETİLDİ — kaynak: NDBC Eğitim Planı.", "// Gerçek ortamda eğitimler Supabase'den gelir (supabase/migrations/20261208000000_course_seed.sql);",
     "// bu liste yalnızca demo mod ve testler içindir.", "", "import '../core/config.dart';", "import 'lms.dart';", "import 'models.dart';", "",
     "final demoCourses = <Course>["]
for c in COURSES:
    d.append("  Course(")
    d.append(f"    id: {dq(cid(c['slug']))},")
    d.append(f"    slug: {dq(c['slug'])},")
    d.append(f"    title: {dq(c['title'])},")
    d.append(f"    subtitle: {dq(c['subtitle'])},")
    d.append(f"    description: {dq(c['description'])},")
    d.append(f"    area: CoolArea.{c['area']},")
    d.append(f"    priceTry: {c['price']},")
    if c['tier']: d.append(f"    includedInTier: Tier.{'icon' if c['tier']=='icon' else 'cool'},")
    if c.get('cover'): d.append(f"    coverUrl: AppConfig.media({dq(c['cover'])}),")
    d.append(f"    instructor: {dq(c['instructor'])},")
    d.append(f"    published: {'true' if c['published'] else 'false'},")
    d.append("    outcomes: [" + ", ".join(dq(o) for o in c['outcomes']) + "],")
    d.append("    lessons: [")
    for i, les in enumerate(c['lessons'], 1):
        t, desc, prev = les[0], les[1], les[2]
        kind = les[3] if len(les) > 3 else 'video'
        d.append("      Lesson(")
        d.append(f"        id: {dq(lid(c['slug'], i))},")
        d.append(f"        courseId: {dq(cid(c['slug']))},")
        d.append(f"        position: {i},")
        d.append(f"        title: {dq(t)},")
        d.append(f"        kind: LessonKind.{kind},")
        d.append(f"        description: {dq(desc)},")
        d.append(f"        isPreview: {'true' if prev else 'false'},")
        d.append("        storagePath: 'demo',")
        d.append("      ),")
    d.append("    ],")
    d.append("  ),")
d.append("];")
open(sys.argv[2], 'w').write("\n".join(d) + "\n")

# ---- SQL ----
s = ["-- NOT DUL, BUT COOL. — Eğitim planındaki eğitimler (NDBC Eğitim Planı)",
     "-- 01 İçimizde Kalanlar (ücretsiz, 5 gün) · 02 Yeni Sezon (ücretli, 30 gün)",
     "-- 03 Bağımsız eğitimler: TASLAK (published = false) — panelden yayına alınır.",
     "-- Videolar yönetim panelinden yüklenir. Tekrar çalıştırmak güvenlidir:",
     "-- mevcut kayıtlar (ve panelde yaptığın değişiklikler) korunur.", ""]
for c in COURSES:
    s.append(f"insert into public.courses (id, slug, title, subtitle, description, area, price_try, included_in_tier, instructor, outcomes, published, sort_order, cover_url) values (")
    s.append(f"  {sq(cid(c['slug']))}, {sq(c['slug'])}, {sq(c['title'])}, {sq(c['subtitle'])},")
    s.append(f"  {sq(c['description'])},")
    outs = "array[" + ", ".join(sq(o) for o in c['outcomes']) + "]::text[]" if c['outcomes'] else "'{}'::text[]"
    s.append(f"  {sq(c['area'])}, {c['price']}, {sq(c['tier'])}, {sq(c['instructor'])}, {outs}, {'true' if c['published'] else 'false'}, {c['sort']}, {sq(('https://notdulbutcool.com/media/' + c['cover']) if c.get('cover') else None)}")
    s.append(") on conflict (slug) do nothing;")
    s.append("")
    s.append("insert into public.lessons (id, course_id, position, title, kind, description, is_preview) values")
    rows = []
    for i, les in enumerate(c['lessons'], 1):
        t, desc, prev = les[0], les[1], les[2]
        kind = les[3] if len(les) > 3 else 'video'
        rows.append(f"  ({sq(lid(c['slug'], i))}, (select id from public.courses where slug = {sq(c['slug'])}), {i}, {sq(t)}, {sq(kind)}, {sq(desc)}, {'true' if prev else 'false'})")
    s.append(",\n".join(rows))
    s.append("on conflict (id) do nothing;")
    s.append("")
open(sys.argv[3], 'w').write("\n".join(s))
print(len(COURSES), 'eğitim,', sum(len(c['lessons']) for c in COURSES), 'ders')
