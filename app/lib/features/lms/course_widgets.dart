import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/lms.dart';
import '../../data/models.dart';
import '../../services/lms.dart';
import '../../widgets/brand.dart';

/// Kapak: yüklenmiş görsel ya da marka renklerinde tipografik kapak.
class CourseCover extends StatelessWidget {
  const CourseCover(
    this.course, {
    super.key,
    this.radius = 20,
    this.titleSize = 26,
  });
  final Course course;
  final double radius;
  final double titleSize;

  static (Color, Color, Color) palette(CoolArea a) => switch (a.index % 4) {
    0 => (Brand.kobalt, Brand.krem, Brand.limon),
    1 => (Brand.mercan, Brand.siyah, Brand.beyaz),
    2 => (Brand.limon, Brand.kobalt, Brand.mercan),
    _ => (Brand.siyah, Brand.krem, Brand.limon),
  };

  @override
  Widget build(BuildContext context) {
    final (bg, fg, ac) = palette(course.area);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: course.coverUrl != null
            ? Image.network(
                course.coverUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _typo(bg, fg, ac),
              )
            : _typo(bg, fg, ac),
      ),
    );
  }

  Widget _typo(Color bg, Color fg, Color ac) => Container(
    color: bg,
    child: Stack(
      children: [
        Positioned(
          right: -30,
          bottom: -40,
          child: Dot(140, ac.withValues(alpha: 0.9)),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                course.area.title,
                style: BrandText.label(color: fg, size: 11),
              ),
              const SizedBox(height: 6),
              Container(width: 26, height: 3, color: ac),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 60),
                child: Text(
                  course.title,
                  style: BrandText.logo(size: titleSize, color: fg),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Fiyat / erişim etiketi.
class AccessChip extends StatelessWidget {
  const AccessChip(this.course, {super.key});
  final Course course;

  @override
  Widget build(BuildContext context) {
    final lms = context.lms;
    final (text, bg, fg) = lms.isPurchased(course)
        ? ('SENİN', Brand.limon, Brand.kobalt)
        : course.isFree
        ? ('ÜCRETSİZ', Brand.limon, Brand.kobalt)
        : lms.hasAccess(course)
        ? ('ÜYELİĞİNE DAHİL', Brand.limon, Brand.kobalt)
        : (formatTry(course.priceTry), Brand.beyaz, Brand.kobalt);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        boxShadow: Brand.golge,
      ),
      child: Text(text, style: BrandText.label(color: fg, size: 13)),
    );
  }
}

class CourseCard extends StatelessWidget {
  const CourseCard(this.course, {super.key});
  final Course course;

  @override
  Widget build(BuildContext context) {
    final lms = context.lms;
    final progress = lms.progressOf(course);
    final access = lms.hasAccess(course);
    return Container(
      decoration: BoxDecoration(
        color: Brand.beyaz,
        borderRadius: BorderRadius.circular(24),
        boxShadow: Brand.golge,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/egitim/${course.slug}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  CourseCover(course, radius: 0),
                  Positioned(right: 14, top: 14, child: AccessChip(course)),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(course.title, style: BrandText.heading(size: 20)),
                    const SizedBox(height: 6),
                    Text(
                      course.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: BrandText.body(size: 15, color: Brand.metin2),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Icon(
                          Icons.play_circle_outline,
                          size: 18,
                          color: Brand.mercan,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            course.summary,
                            style: BrandText.body(
                              size: 14,
                              color: Brand.metin2,
                            ),
                          ),
                        ),
                        if (!access && course.includedInTier != null)
                          Text(
                            '${tierShort(course.includedInTier!)}’A DAHİL',
                            style: BrandText.label(
                              color: Brand.mercan,
                              size: 11,
                            ),
                          ),
                      ],
                    ),
                    if (access && progress > 0) ...[
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          color: Brand.mercan,
                          backgroundColor: Brand.mercanSoft,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '%${(progress * 100).round()} tamamlandı',
                        style: BrandText.body(size: 13, color: Brand.metin2),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Duyarlı ızgara.
class CourseGrid extends StatelessWidget {
  const CourseGrid(this.courses, {super.key, this.maxCols = 3});
  final List<Course> courses;
  final int maxCols;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final cols = c.maxWidth >= 900 ? maxCols : (c.maxWidth >= 600 ? 2 : 1);
      const gap = 20.0;
      final w = (c.maxWidth - (cols - 1) * gap) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final course in courses)
            SizedBox(width: w, child: CourseCard(course)),
        ],
      );
    },
  );
}

IconData lessonIcon(Lesson l) => l.kind == LessonKind.pdf
    ? Icons.picture_as_pdf_outlined
    : Icons.play_circle_outline;
