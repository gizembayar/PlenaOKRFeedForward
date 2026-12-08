# Eğitim kataloğu üreticisi

`courses.py` NDBC Eğitim Planı'ndaki eğitimlerin tek kaynağıdır. Değiştirdikten sonra:

```bash
python3 -I tools/courses/build.py tools/courses \
  app/lib/data/course_catalog.dart \
  supabase/migrations/20261208000000_course_seed.sql
```

Yayındaki eğitimleri değiştirmek için yönetim panelini (`/admin`) kullanın; SQL yalnızca ilk kurulum içindir ve var olan kayıtların üzerine yazmaz.
