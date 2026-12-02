import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../services/lms.dart';
import '../../services/session.dart';
import '../../widgets/brand.dart';
import '../../widgets/public_scaffold.dart';
import 'course_widgets.dart';

/// /egitimler — herkese açık eğitim kataloğu.
class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final lms = context.lms;
    final signedIn = context.session.signedIn;
    final mine = signedIn ? lms.myCourses : const [];
    final wide = MediaQuery.sizeOf(context).width >= 900;

    return PublicScaffold(
      children: [
        Container(
          clipBehavior: Clip.hardEdge,
          decoration: const BoxDecoration(color: Brand.kobalt),
          child: Stack(
            children: [
              Positioned(
                right: -60,
                top: -80,
                child: Dot(wide ? 320 : 200, Brand.limon),
              ),
              Positioned(
                right: wide ? 220 : 60,
                bottom: -60,
                child: Dot(wide ? 150 : 100, Brand.mercan),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: wide ? 80 : 48),
                child: MaxWidth(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'EĞİTİMLER',
                        style: BrandText.label(color: Brand.limon, size: 13),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Kendi hızında,\nkendi evinde.',
                        style: BrandText.logo(
                          size: wide ? 64 : 42,
                          color: Brand.krem,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Text(
                          'Kısa videolar ve uygulamalı PDF kitapçıklar. Bir kez satın al, '
                          'ömür boyu izle. COOL ve Premium üyeliklere dahil eğitimler de var.',
                          style: BrandText.body(color: Brand.krem, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 56),
        MaxWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (lms.loading && lms.courses.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (lms.error != null)
                Text(lms.error!, style: BrandText.body(color: Brand.mercan))
              else ...[
                if (mine.isNotEmpty) ...[
                  Text('Eğitimlerim', style: BrandText.logo(size: 34)),
                  const SizedBox(height: 24),
                  CourseGrid([...mine]),
                  const SizedBox(height: 64),
                ],
                Text('Tüm eğitimler', style: BrandText.logo(size: 34)),
                const SizedBox(height: 24),
                if (lms.publishedCourses.isEmpty)
                  Text(
                    'Yeni eğitimler çok yakında.',
                    style: BrandText.body(color: Brand.metin2),
                  )
                else
                  CourseGrid(lms.publishedCourses),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
