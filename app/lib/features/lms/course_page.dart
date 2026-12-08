import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme.dart';
import '../../data/lms.dart';
import '../../services/backend.dart';
import '../../services/billing.dart';
import '../../services/lms.dart';
import '../../services/session.dart';
import '../../widgets/brand.dart';
import '../../widgets/public_scaffold.dart';
import 'course_widgets.dart';

/// /egitim/:slug — eğitim tanıtım ve satın alma sayfası.
class CoursePage extends StatefulWidget {
  const CoursePage({super.key, required this.slug, this.status});
  final String slug;
  final String? status;

  @override
  State<CoursePage> createState() => _CoursePageState();
}

class _CoursePageState extends State<CoursePage> {
  bool _busy = false;
  bool _confirming = false;

  @override
  void initState() {
    super.initState();
    if (widget.status == 'basarili') {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final c = context.lmsRead.bySlug(widget.slug);
        if (c == null) return;
        setState(() => _confirming = true);
        final ok = await context.lmsRead.waitForEnrollment(c);
        if (!mounted) return;
        setState(() => _confirming = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? 'Eğitim senin! İlk dersle başlayabilirsin.'
                  : 'Ödemen alındı; erişimin birkaç dakika içinde açılacak.',
            ),
          ),
        );
      });
    }
  }

  Future<void> _buy(Course c) async {
    final session = context.sessionRead;
    if (!session.signedIn) {
      context.go('/kayit?sonra=/egitim/${c.slug}');
      return;
    }
    if (purchaseHiddenOnThisPlatform) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Eğitimleri notdulbutcool.com üzerinden satın alabilirsin.',
          ),
        ),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final url = await context.lmsRead.checkout(c);
      if (!mounted) return;
      if (url == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demo mod: eğitim satın alındı.')),
        );
      } else {
        await launchUrl(
          url,
          mode: kIsWeb
              ? LaunchMode.platformDefault
              : LaunchMode.inAppBrowserView,
          webOnlyWindowName: '_self',
        );
      }
    } on AuthFailure catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _open(Course c, Lesson l) =>
      context.push('/egitim/${c.slug}/ders/${l.id}');

  @override
  Widget build(BuildContext context) {
    final lms = context.lms;
    final c = lms.bySlug(widget.slug);
    if (c == null) {
      return PublicScaffold(
        children: [
          Padding(
            padding: const EdgeInsets.all(64),
            child: Center(
              child: lms.loading
                  ? const CircularProgressIndicator()
                  : Text('Eğitim bulunamadı.', style: BrandText.heading()),
            ),
          ),
        ],
      );
    }
    final wide = MediaQuery.sizeOf(context).width >= 980;
    final buyBox = _BuyBox(
      course: c,
      busy: _busy || _confirming,
      onBuy: () => _buy(c),
      onStart: () {
        final l = lms.nextLesson(c);
        if (l != null) _open(c, l);
      },
    );

    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (c.outcomes.isNotEmpty) ...[
          Text('Bu eğitimde', style: BrandText.logo(size: 30)),
          const SizedBox(height: 16),
          for (final o in c.outcomes)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle, color: Brand.mercan, size: 22),
                  const SizedBox(width: 12),
                  Expanded(child: Text(o, style: BrandText.body(size: 17))),
                ],
              ),
            ),
          const SizedBox(height: 36),
        ],
        Text('İçerik', style: BrandText.logo(size: 30)),
        const SizedBox(height: 6),
        Text(c.summary, style: BrandText.body(color: Brand.metin2)),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Brand.beyaz,
            borderRadius: BorderRadius.circular(22),
            boxShadow: Brand.golge,
          ),
          child: Column(
            children: [
              for (final (i, l) in c.lessons.indexed) ...[
                if (i > 0) const Divider(height: 1, color: Brand.cizgi),
                _LessonRow(course: c, lesson: l, onTap: () => _open(c, l)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 36),
        Text('Hakkında', style: BrandText.logo(size: 30)),
        const SizedBox(height: 12),
        Text(c.description, style: BrandText.body(size: 17)),
      ],
    );

    return PublicScaffold(
      children: [
        Container(
          color: Brand.krem,
          padding: EdgeInsets.symmetric(vertical: wide ? 56 : 28),
          child: MaxWidth(
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: _Header(course: c)),
                      const SizedBox(width: 40),
                      Expanded(flex: 4, child: buyBox),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Header(course: c),
                      const SizedBox(height: 24),
                      buyBox,
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 40),
        MaxWidth(
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: main),
                    const SizedBox(width: 40),
                    const Expanded(flex: 4, child: SizedBox()),
                  ],
                )
              : main,
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.course});
  final Course course;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextButton.icon(
        onPressed: () => context.go('/egitimler'),
        icon: const Icon(Icons.arrow_back, size: 18),
        label: const Text('Tüm eğitimler'),
      ),
      const SizedBox(height: 12),
      CourseCover(course, radius: 24, titleSize: 40),
      const SizedBox(height: 24),
      Text(
        course.area.title.trUpper,
        style: BrandText.label(color: Brand.mercan, size: 13),
      ),
      const SizedBox(height: 8),
      Text(course.title, style: BrandText.logo(size: 44)),
      const SizedBox(height: 10),
      Text(
        course.subtitle,
        style: BrandText.heading(size: 20, color: Brand.siyah),
      ),
      if (course.instructor != null) ...[
        const SizedBox(height: 12),
        Text(
          'Eğitmen: ${course.instructor}',
          style: BrandText.body(color: Brand.metin2),
        ),
      ],
    ],
  );
}

class _BuyBox extends StatelessWidget {
  const _BuyBox({
    required this.course,
    required this.busy,
    required this.onBuy,
    required this.onStart,
  });

  final Course course;
  final bool busy;
  final VoidCallback onBuy;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final lms = context.lms;
    final access = lms.hasAccess(course);
    final progress = lms.progressOf(course);
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: access ? Brand.kobalt : Brand.beyaz,
        borderRadius: BorderRadius.circular(28),
        boxShadow: Brand.golge,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (access) ...[
            Text(
              'EĞİTİMİN HAZIR',
              style: BrandText.label(color: Brand.limon, size: 13),
            ),
            const SizedBox(height: 10),
            Text(
              progress == 0
                  ? 'Bu defa kendin için.'
                  : 'Kaldığın yerden devam et.',
              style: BrandText.logo(size: 30, color: Brand.krem),
            ),
            if (progress > 0) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  color: Brand.limon,
                  backgroundColor: const Color(0x33F5EFDD),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '%${(progress * 100).round()} tamamlandı',
                style: BrandText.body(color: Brand.krem, size: 14),
              ),
            ],
            const SizedBox(height: 22),
            FilledButton(
              onPressed: onStart,
              style: FilledButton.styleFrom(
                backgroundColor: Brand.limon,
                foregroundColor: Brand.kobalt,
              ),
              child: Text(progress == 0 ? 'İlk dersle başla' : 'Devam et'),
            ),
          ] else ...[
            Text(
              course.isFree ? 'Ücretsiz' : formatTry(course.priceTry),
              style: BrandText.logo(size: 48),
            ),
            const SizedBox(height: 4),
            Text(
              'Tek seferlik ödeme · ömür boyu erişim',
              style: BrandText.body(size: 15, color: Brand.metin2),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: busy ? null : onBuy,
              child: busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Brand.krem,
                      ),
                    )
                  : Text(course.isFree ? 'Hemen başla' : 'Satın al'),
            ),
            if (course.includedInTier != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Brand.limonSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${tierShort(course.includedInTier!)} üyeliğe dahil',
                      style: BrandText.heading(size: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Üye olursan bu eğitim ve daha fazlası ücretsiz.',
                      style: BrandText.body(size: 14),
                    ),
                    TextButton(
                      onPressed: () => context.go('/uyelik'),
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      child: const Text('Üyelikleri incele →'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            for (final t in [
              [
                '${course.lessons.length} ders',
                if (course.videoCount > 0) '${course.videoCount} video',
                if (course.pdfCount > 0) '${course.pdfCount} PDF',
              ].join(' · '),
              'Web ve mobil uygulamada izle',
              'Güvenli ödeme: Stripe',
            ])
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    const Icon(Icons.check, size: 18, color: Brand.mercan),
                    const SizedBox(width: 8),
                    Expanded(child: Text(t, style: BrandText.body(size: 14))),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.course,
    required this.lesson,
    required this.onTap,
  });
  final Course course;
  final Lesson lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lms = context.lms;
    final open = lms.canOpen(course, lesson);
    final done = lms.isCompleted(lesson.id);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      onTap: open ? onTap : null,
      leading: CircleAvatar(
        backgroundColor: done ? Brand.kobalt : Brand.krem,
        foregroundColor: done ? Brand.krem : Brand.kobalt,
        child: done
            ? const Icon(Icons.check, size: 20)
            : Text('${lesson.position}'),
      ),
      title: Text(
        lesson.title,
        style: BrandText.body(size: 16).copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        [
          lesson.kind.label,
          if (lesson.durationMinutes != null) '${lesson.durationMinutes} dk',
        ].join(' · '),
        style: BrandText.body(size: 13, color: Brand.metin2),
      ),
      trailing: lesson.isPreview && !lms.hasAccess(course)
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Brand.limon,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text('ÖNİZLE', style: BrandText.label(size: 11)),
            )
          : Icon(
              open ? lessonIcon(lesson) : Icons.lock_outline,
              color: open ? Brand.kobalt : Brand.metin2,
            ),
    );
  }
}
