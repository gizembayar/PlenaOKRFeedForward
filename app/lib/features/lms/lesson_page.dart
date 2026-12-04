import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../../core/theme.dart';
import '../../data/lms.dart';
import '../../services/backend.dart';
import '../../services/lms.dart';
import '../../services/session.dart';
import '../../widgets/brand.dart';
import 'course_widgets.dart';

/// /egitim/:slug/ders/:lessonId — ders oynatıcı.
class LessonPage extends StatelessWidget {
  const LessonPage({super.key, required this.slug, required this.lessonId});
  final String slug;
  final String lessonId;

  @override
  Widget build(BuildContext context) {
    final lms = context.lms;
    final c = lms.bySlug(slug);
    final idx = c?.lessons.indexWhere((l) => l.id == lessonId) ?? -1;
    if (c == null || idx < 0) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: lms.loading
              ? const CircularProgressIndicator()
              : Text('Ders bulunamadı.', style: BrandText.heading()),
        ),
      );
    }
    final lesson = c.lessons[idx];
    final prev = idx > 0 ? c.lessons[idx - 1] : null;
    final next = idx < c.lessons.length - 1 ? c.lessons[idx + 1] : null;
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final allowed = lms.canOpen(c, lesson);
    final needsLogin = !context.session.signedIn && !lesson.isPreview;

    void go(Lesson l) =>
        context.pushReplacement('/egitim/${c.slug}/ders/${l.id}');

    final content = ListView(
      padding: EdgeInsets.all(wide ? 32 : 16),
      children: [
        if (needsLogin)
          _Gate(
            title: 'Önce giriş yap',
            text: 'Bu dersi izlemek için hesabına giriş yapmalısın.',
            action: 'Giriş yap',
            onTap: () =>
                context.go('/giris?sonra=/egitim/${c.slug}/ders/${lesson.id}'),
          )
        else if (!allowed)
          _Gate(
            title: 'Bu ders kilitli',
            text: 'Eğitimi satın alarak ya da kapsayan bir üyelikle tüm derslere erişebilirsin.',
            action: 'Eğitimi incele',
            onTap: () => context.go('/egitim/${c.slug}'),
          )
        else if (lesson.kind == LessonKind.video)
          _VideoLesson(key: ValueKey(lesson.id), course: c, lesson: lesson)
        else
          _PdfLesson(key: ValueKey(lesson.id), lesson: lesson),
        const SizedBox(height: 24),
        Text(
          'DERS ${lesson.position} / ${c.lessons.length}',
          style: BrandText.label(color: Brand.mercan),
        ),
        const SizedBox(height: 8),
        Text(lesson.title, style: BrandText.logo(size: wide ? 36 : 28)),
        if (lesson.description != null && lesson.description!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(lesson.description!, style: BrandText.body(size: 17)),
        ],
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (allowed && context.session.signedIn)
              lms.isCompleted(lesson.id)
                  ? const Chip(
                      avatar: Icon(Icons.check_circle, color: Brand.kobalt),
                      label: Text('Tamamlandı'),
                    )
                  : FilledButton.icon(
                      onPressed: () async {
                        await lms.markCompleted(lesson);
                        if (next != null && context.mounted) go(next);
                      },
                      icon: const Icon(Icons.check),
                      label: Text(
                        next == null ? 'Tamamladım' : 'Tamamladım, sıradaki',
                      ),
                    ),
            if (prev != null)
              OutlinedButton.icon(
                onPressed: () => go(prev),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Önceki'),
              ),
            if (next != null)
              OutlinedButton.icon(
                onPressed: () => go(next),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Sonraki'),
              ),
          ],
        ),
        if (!wide) ...[
          const SizedBox(height: 32),
          _Curriculum(course: c, current: lesson, onSelect: go),
        ],
      ],
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Eğitime dön',
          onPressed: () => context.go('/egitim/${c.slug}'),
        ),
        title: Text(c.title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: lms.progressOf(c),
            minHeight: 4,
            color: Brand.mercan,
            backgroundColor: Brand.cizgi,
          ),
        ),
      ),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: content),
                SizedBox(
                  width: 380,
                  child: Container(
                    color: Brand.beyaz,
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        _Curriculum(course: c, current: lesson, onSelect: go),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : content,
    );
  }
}

class _Gate extends StatelessWidget {
  const _Gate({
    required this.title,
    required this.text,
    required this.action,
    required this.onTap,
  });
  final String title;
  final String text;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 16 / 9,
    child: Container(
      decoration: BoxDecoration(
        color: Brand.kobalt,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock_outline, color: Brand.limon, size: 40),
          const SizedBox(height: 12),
          Text(
            title,
            style: BrandText.logo(size: 28, color: Brand.krem),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: BrandText.body(color: Brand.krem),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              backgroundColor: Brand.limon,
              foregroundColor: Brand.kobalt,
            ),
            child: Text(action),
          ),
        ],
      ),
    ),
  );
}

/// Video oynatıcı: geçici imzalı URL ile oynatır, %90'da otomatik tamamlar.
class _VideoLesson extends StatefulWidget {
  const _VideoLesson({super.key, required this.course, required this.lesson});
  final Course course;
  final Lesson lesson;

  @override
  State<_VideoLesson> createState() => _VideoLessonState();
}

class _VideoLessonState extends State<_VideoLesson> {
  VideoPlayerController? _c;
  String? _error;
  double _speed = 1;
  bool _autoCompleted = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final url = await context.lmsRead.fileUrl(widget.lesson);
      final c = VideoPlayerController.networkUrl(url);
      await c.initialize();
      c.addListener(_tick);
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() => _c = c);
    } on AuthFailure catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(
        () =>
            _error = 'Video yüklenemedi. Bağlantını kontrol edip tekrar dene.',
      );
    }
  }

  void _tick() {
    final c = _c;
    if (c == null) return;
    final v = c.value;
    if (!_autoCompleted &&
        v.duration > Duration.zero &&
        v.position.inMilliseconds >= v.duration.inMilliseconds * 0.9) {
      _autoCompleted = true;
      context.lmsRead.markCompleted(widget.lesson);
    }
    setState(() {});
  }

  @override
  void dispose() {
    _c?.removeListener(_tick);
    _c?.dispose();
    super.dispose();
  }

  String _fmt(Duration d) =>
      '${d.inMinutes.toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final c = _c;
    if (_error != null) {
      return _Gate(
        title: 'Bir sorun var',
        text: _error!,
        action: 'Tekrar dene',
        onTap: () {
          setState(() => _error = null);
          _load();
        },
      );
    }
    if (c == null) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: Container(
          decoration: BoxDecoration(
            color: Brand.siyah,
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Center(
            child: CircularProgressIndicator(color: Brand.limon),
          ),
        ),
      );
    }
    final v = c.value;
    // Dikey videolar geniş ekranda taşmasın: yükseklik ekranın %65'i ile sınırlı.
    final maxH = MediaQuery.sizeOf(context).height * 0.65;
    final ratio = v.aspectRatio == 0 ? 16 / 9 : v.aspectRatio;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxH * ratio < 480 ? 480 : maxH * ratio,
        ),
        child: _player(c, v),
      ),
    );
  }

  Widget _player(VideoPlayerController c, VideoPlayerValue v) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        color: Brand.siyah,
        child: Column(
          children: [
            GestureDetector(
              onTap: () => v.isPlaying ? c.pause() : c.play(),
              child: AspectRatio(
                aspectRatio: v.aspectRatio == 0 ? 16 / 9 : v.aspectRatio,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    VideoPlayer(c),
                    if (!v.isPlaying)
                      Container(
                        width: 76,
                        height: 76,
                        decoration: const BoxDecoration(
                          color: Brand.limon,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          size: 48,
                          color: Brand.kobalt,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            VideoProgressIndicator(
              c,
              allowScrubbing: true,
              padding: const EdgeInsets.symmetric(vertical: 6),
              colors: const VideoProgressColors(
                playedColor: Brand.mercan,
                bufferedColor: Color(0x55F5EFDD),
                backgroundColor: Color(0x22F5EFDD),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 12, 6),
              child: Row(
                children: [
                  IconButton(
                    color: Brand.krem,
                    tooltip: v.isPlaying ? 'Duraklat' : 'Oynat',
                    icon: Icon(v.isPlaying ? Icons.pause : Icons.play_arrow),
                    onPressed: () => v.isPlaying ? c.pause() : c.play(),
                  ),
                  IconButton(
                    color: Brand.krem,
                    tooltip: '10 sn geri',
                    icon: const Icon(Icons.replay_10),
                    onPressed: () =>
                        c.seekTo(v.position - const Duration(seconds: 10)),
                  ),
                  IconButton(
                    color: Brand.krem,
                    tooltip: v.volume == 0 ? 'Sesi aç' : 'Sesi kapat',
                    icon: Icon(
                      v.volume == 0 ? Icons.volume_off : Icons.volume_up,
                    ),
                    onPressed: () => c.setVolume(v.volume == 0 ? 1 : 0),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${_fmt(v.position)} / ${_fmt(v.duration)}',
                    style: BrandText.body(color: Brand.krem, size: 13),
                  ),
                  const Spacer(),
                  PopupMenuButton<double>(
                    tooltip: 'Oynatma hızı',
                    initialValue: _speed,
                    onSelected: (s) {
                      setState(() => _speed = s);
                      c.setPlaybackSpeed(s);
                    },
                    itemBuilder: (_) => [
                      for (final s in [0.75, 1.0, 1.25, 1.5, 2.0])
                        PopupMenuItem(value: s, child: Text('${s}x')),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        '${_speed}x',
                        style: BrandText.label(color: Brand.krem, size: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PdfLesson extends StatefulWidget {
  const _PdfLesson({super.key, required this.lesson});
  final Lesson lesson;

  @override
  State<_PdfLesson> createState() => _PdfLessonState();
}

class _PdfLessonState extends State<_PdfLesson> {
  bool _busy = false;

  Future<void> _open() async {
    setState(() => _busy = true);
    try {
      final url = await context.lmsRead.fileUrl(widget.lesson);
      await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      );
      if (mounted) await context.lmsRead.markCompleted(widget.lesson);
    } on AuthFailure catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(32),
    decoration: BoxDecoration(
      color: Brand.limon,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Stack(
      children: [
        const Positioned(right: -20, top: -20, child: Dot(110, Brand.mercan)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.picture_as_pdf_outlined,
              size: 48,
              color: Brand.kobalt,
            ),
            const SizedBox(height: 16),
            Text('Çalışma kitapçığı', style: BrandText.logo(size: 30)),
            const SizedBox(height: 8),
            Text(
              'PDF’i aç, istersen yazdır ya da indir. Kalem kâğıt hazırla: bu kısım senin.',
              style: BrandText.body(size: 16),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _busy ? null : _open,
              icon: const Icon(Icons.open_in_new),
              label: Text(_busy ? 'Açılıyor…' : 'PDF’i aç'),
            ),
          ],
        ),
      ],
    ),
  );
}

class _Curriculum extends StatelessWidget {
  const _Curriculum({
    required this.course,
    required this.current,
    required this.onSelect,
  });
  final Course course;
  final Lesson current;
  final void Function(Lesson) onSelect;

  @override
  Widget build(BuildContext context) {
    final lms = context.lms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('EĞİTİM İÇERİĞİ', style: BrandText.label()),
        const SizedBox(height: 12),
        for (final l in course.lessons)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Material(
              color: l.id == current.id ? Brand.kobaltSoft : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                enabled: lms.canOpen(course, l),
                onTap: () => onSelect(l),
                leading: Icon(
                  lms.isCompleted(l.id)
                      ? Icons.check_circle
                      : lms.canOpen(course, l)
                      ? lessonIcon(l)
                      : Icons.lock_outline,
                  color: lms.isCompleted(l.id) ? Brand.mercan : Brand.kobalt,
                ),
                title: Text(
                  '${l.position}. ${l.title}',
                  style: BrandText.body(size: 15),
                ),
                subtitle: l.durationMinutes == null
                    ? null
                    : Text(
                        '${l.durationMinutes} dk',
                        style: BrandText.body(size: 13, color: Brand.metin2),
                      ),
              ),
            ),
          ),
      ],
    );
  }
}
