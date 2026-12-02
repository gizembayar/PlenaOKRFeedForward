import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/lms.dart';
import '../../data/models.dart';
import '../../services/backend.dart';
import '../../services/lms.dart';
import '../../widgets/brand.dart';
import '../lms/course_widgets.dart';
import 'admin_page.dart';

/// /admin/egitim/:id — eğitim ve ders düzenleme.
class AdminCoursePage extends StatefulWidget {
  const AdminCoursePage({super.key, required this.courseId});
  final String courseId;

  @override
  State<AdminCoursePage> createState() => _AdminCoursePageState();
}

class _AdminCoursePageState extends State<AdminCoursePage> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title,
      _slug,
      _subtitle,
      _desc,
      _price,
      _instructor,
      _outcomes;
  late CoolArea _area;
  Tier? _tier;
  late bool _published;
  String? _coverUrl;
  bool _saving = false;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    final c = context.lmsRead.byId(widget.courseId);
    if (c == null) return;
    _title = TextEditingController(text: c.title);
    _slug = TextEditingController(text: c.slug);
    _subtitle = TextEditingController(text: c.subtitle);
    _desc = TextEditingController(text: c.description);
    _price = TextEditingController(text: c.priceTry.toString());
    _instructor = TextEditingController(text: c.instructor ?? '');
    _outcomes = TextEditingController(text: c.outcomes.join('\n'));
    _area = c.area;
    _tier = c.includedInTier;
    _published = c.published;
    _coverUrl = c.coverUrl;
    _ready = true;
  }

  @override
  void dispose() {
    if (_ready) {
      for (final c in [
        _title,
        _slug,
        _subtitle,
        _desc,
        _price,
        _instructor,
        _outcomes,
      ]) {
        c.dispose();
      }
    }
    super.dispose();
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _save(Course c) async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await context.lmsRead.saveCourse(
        c.copyWith(
          title: _title.text.trim(),
          slug: slugify(_slug.text.isEmpty ? _title.text : _slug.text),
          subtitle: _subtitle.text.trim(),
          description: _desc.text.trim(),
          priceTry: int.tryParse(_price.text.trim()) ?? 0,
          instructor: _instructor.text.trim().isEmpty
              ? null
              : _instructor.text.trim(),
          outcomes: _outcomes.text
              .split('\n')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList(),
          area: _area,
          includedInTier: _tier,
          clearIncludedTier: _tier == null,
          published: _published,
          coverUrl: _coverUrl,
        ),
      );
      _snack('Kaydedildi.');
    } catch (e) {
      _snack('Kaydedilemedi: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _uploadCover(Course c) async {
    final picked = await pickFile(context, extensions: ['jpg', 'jpeg', 'png']);
    if (picked == null || !mounted) return;
    try {
      final url = await context.lmsRead.uploadCover(
        c,
        fileName: picked.$1,
        bytes: picked.$2,
      );
      setState(() => _coverUrl = url);
      _snack('Kapak yüklendi. Kaydetmeyi unutma.');
    } on AuthFailure catch (e) {
      _snack(e.message);
    } catch (e) {
      _snack('Yükleme başarısız: $e');
    }
  }

  Future<void> _addLesson(Course c) async {
    final l = await showDialog<Lesson>(
      context: context,
      builder: (_) => _LessonDialog(
        lesson: Lesson(
          id: Lms.newId(),
          courseId: c.id,
          position: c.lessons.length + 1,
          title: '',
          kind: LessonKind.video,
        ),
      ),
    );
    if (l != null && mounted) await context.lmsRead.saveLesson(l);
  }

  Future<void> _delete(Course c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Eğitimi sil?'),
        content: Text(
          '“${c.title}” ve tüm dersleri silinecek. Satın alan kullanıcılar erişimini kaybeder.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Brand.mercan),
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.lmsRead.deleteCourse(c);
    if (mounted) context.go('/admin');
  }

  @override
  Widget build(BuildContext context) {
    final lms = context.lms;
    final c = lms.byId(widget.courseId);
    if (c == null || !_ready) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Eğitim bulunamadı.')),
      );
    }
    final wide = MediaQuery.sizeOf(context).width >= 1000;

    final details = Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionLabel('Bilgiler'),
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Eğitim adı'),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Gerekli' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _slug,
            decoration: const InputDecoration(
              labelText: 'Adres (notdulbutcool.com/egitim/…)',
              helperText: 'Boş bırakırsan addan üretilir',
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _subtitle,
            decoration: const InputDecoration(labelText: 'Kısa açıklama'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _desc,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Hakkında',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _outcomes,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: '“Bu eğitimde” maddeleri',
              helperText: 'Her satıra bir madde',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _instructor,
            decoration: const InputDecoration(labelText: 'Eğitmen'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<CoolArea>(
            initialValue: _area,
            decoration: const InputDecoration(labelText: 'COOL alanı'),
            items: [
              for (final a in CoolArea.values)
                DropdownMenuItem(value: a, child: Text(a.title)),
            ],
            onChanged: (v) => setState(() => _area = v ?? _area),
          ),
          const SectionLabel('Satış'),
          TextFormField(
            controller: _price,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Fiyat (TL)',
              helperText: '0 = ücretsiz eğitim',
              prefixText: '₺ ',
            ),
            validator: (v) =>
                int.tryParse(v?.trim() ?? '') == null ? 'Sayı gir' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Tier?>(
            initialValue: _tier,
            decoration: const InputDecoration(
              labelText: 'Üyeliğe dahil mi?',
              helperText: 'Seçilen üyelik ve üstü bu eğitimi ücretsiz izler',
            ),
            items: const [
              DropdownMenuItem(
                value: null,
                child: Text('Hayır — sadece satın alma'),
              ),
              DropdownMenuItem(
                value: Tier.cool,
                child: Text('COOL ve Premium üyelere dahil'),
              ),
              DropdownMenuItem(
                value: Tier.icon,
                child: Text('Sadece Premium üyelere dahil'),
              ),
            ],
            onChanged: (v) => setState(() => _tier = v),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _published,
            onChanged: (v) => setState(() => _published = v),
            title: const Text('Yayında'),
            subtitle: const Text('Kapalıyken eğitimi sadece yöneticiler görür'),
          ),
          const SectionLabel('Kapak'),
          CourseCover(
            c.copyWith(title: _title.text, coverUrl: _coverUrl, area: _area),
            titleSize: 28,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: () => _uploadCover(c),
                icon: const Icon(Icons.image_outlined),
                label: const Text('Kapak görseli yükle'),
              ),
              if (_coverUrl != null)
                TextButton(
                  onPressed: () => setState(() => _coverUrl = null),
                  child: const Text('Tipografik kapağa dön'),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: _saving ? null : () => _save(c),
                  child: Text(_saving ? 'Kaydediliyor…' : 'Kaydet'),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                tooltip: 'Eğitimi sil',
                onPressed: () => _delete(c),
                icon: const Icon(Icons.delete_outline, color: Brand.mercan),
              ),
            ],
          ),
        ],
      ),
    );

    final lessons = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(
          'Dersler (${c.lessons.length})',
          trailing: TextButton.icon(
            onPressed: () => _addLesson(c),
            icon: const Icon(Icons.add),
            label: const Text('Ders ekle'),
          ),
        ),
        if (c.lessons.isEmpty)
          CoolCard(
            onTap: () => _addLesson(c),
            child: Text(
              'İlk dersi ekle: video ya da PDF.',
              style: BrandText.body(),
            ),
          )
        else
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorderItem: (from, to) {
              final list = [...c.lessons];
              final item = list.removeAt(from);
              list.insert(to, item);
              context.lmsRead.reorder(c, list);
            },
            children: [
              for (final (i, l) in c.lessons.indexed)
                _LessonAdminTile(key: ValueKey(l.id), index: i, lesson: l),
            ],
          ),
        const SizedBox(height: 12),
        Text(
          'Sürükleyerek sırala. Önizleme işaretli dersler satın almadan izlenebilir.',
          style: BrandText.body(size: 13, color: Brand.metin2),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(c.title),
        actions: [
          if (c.published)
            TextButton.icon(
              onPressed: () => context.push('/egitim/${c.slug}'),
              icon: const Icon(Icons.visibility_outlined),
              label: const Text('Sayfayı gör'),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 64),
        children: [
          MaxWidth(
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: details),
                      const SizedBox(width: 40),
                      Expanded(flex: 6, child: lessons),
                    ],
                  )
                : Column(children: [details, lessons]),
          ),
        ],
      ),
    );
  }
}

class _LessonAdminTile extends StatefulWidget {
  const _LessonAdminTile({
    super.key,
    required this.index,
    required this.lesson,
  });
  final int index;
  final Lesson lesson;

  @override
  State<_LessonAdminTile> createState() => _LessonAdminTileState();
}

class _LessonAdminTileState extends State<_LessonAdminTile> {
  bool _uploading = false;

  Future<void> _upload() async {
    final l = widget.lesson;
    final lms = context.lmsRead;
    final messenger = ScaffoldMessenger.of(context);
    final picked = await pickFile(
      context,
      extensions: l.kind == LessonKind.pdf
          ? ['pdf']
          : ['mp4', 'mov', 'webm', 'm4v'],
    );
    if (picked == null) return;
    setState(() => _uploading = true);
    try {
      await lms.uploadLessonFile(l, fileName: picked.$1, bytes: picked.$2);
      messenger.showSnackBar(
        SnackBar(content: Text('“${l.title}” dosyası yüklendi.')),
      );
    } on AuthFailure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Yükleme başarısız: $e')));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _edit() async {
    final updated = await showDialog<Lesson>(
      context: context,
      builder: (_) => _LessonDialog(lesson: widget.lesson),
    );
    if (updated != null && mounted) await context.lmsRead.saveLesson(updated);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Dersi sil?'),
        content: Text(
          '“${widget.lesson.title}” ve yüklenen dosyası silinecek.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Brand.mercan),
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.lmsRead.deleteLesson(widget.lesson);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lesson;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Brand.beyaz,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: widget.index,
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.drag_indicator, color: Brand.metin2),
                ),
              ),
              Icon(lessonIcon(l), color: Brand.kobalt),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l.position}. ${l.title}',
                      style: BrandText.body(size: 15)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          l.hasFile
                              ? Icons.cloud_done_outlined
                              : Icons.cloud_off_outlined,
                          size: 16,
                          color: l.hasFile ? Brand.kobalt : Brand.mercan,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            [
                              l.hasFile ? 'Dosya yüklü' : 'Dosya yok',
                              if (l.durationMinutes != null)
                                '${l.durationMinutes} dk',
                              if (l.isPreview) 'Önizleme',
                            ].join(' · '),
                            style: BrandText.body(
                              size: 13,
                              color: Brand.metin2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_uploading)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                IconButton(
                  tooltip: l.kind == LessonKind.pdf
                      ? 'PDF yükle'
                      : 'Video yükle',
                  onPressed: _upload,
                  icon: const Icon(Icons.upload_file, color: Brand.kobalt),
                ),
              IconButton(
                tooltip: 'Düzenle',
                onPressed: _edit,
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Sil',
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline, color: Brand.mercan),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LessonDialog extends StatefulWidget {
  const _LessonDialog({required this.lesson});
  final Lesson lesson;

  @override
  State<_LessonDialog> createState() => _LessonDialogState();
}

class _LessonDialogState extends State<_LessonDialog> {
  late final _title = TextEditingController(text: widget.lesson.title);
  late final _desc = TextEditingController(
    text: widget.lesson.description ?? '',
  );
  late final _minutes = TextEditingController(
    text: widget.lesson.durationMinutes?.toString() ?? '',
  );
  late LessonKind _kind = widget.lesson.kind;
  late bool _preview = widget.lesson.isPreview;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _minutes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.lesson.title.isEmpty ? 'Yeni ders' : 'Dersi düzenle'),
    content: SizedBox(
      width: 460,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<LessonKind>(
              segments: const [
                ButtonSegment(
                  value: LessonKind.video,
                  icon: Icon(Icons.play_circle_outline),
                  label: Text('Video'),
                ),
                ButtonSegment(
                  value: LessonKind.pdf,
                  icon: Icon(Icons.picture_as_pdf_outlined),
                  label: Text('PDF'),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: widget.lesson.hasFile
                  ? null
                  : (s) => setState(() => _kind = s.first),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _title,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Ders adı'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _desc,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Açıklama (isteğe bağlı)',
                alignLabelWithHint: true,
              ),
            ),
            if (_kind == LessonKind.video) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _minutes,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Süre (dakika)'),
              ),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _preview,
              onChanged: (v) => setState(() => _preview = v),
              title: const Text('Önizleme dersi'),
              subtitle: const Text('Satın almadan herkes izleyebilir'),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Vazgeç'),
      ),
      FilledButton(
        onPressed: () {
          if (_title.text.trim().isEmpty) return;
          Navigator.pop(
            context,
            Lesson(
              id: widget.lesson.id,
              courseId: widget.lesson.courseId,
              position: widget.lesson.position,
              title: _title.text.trim(),
              kind: _kind,
              description: _desc.text.trim().isEmpty ? null : _desc.text.trim(),
              durationMinutes: _kind == LessonKind.video
                  ? int.tryParse(_minutes.text.trim())
                  : null,
              storagePath: widget.lesson.storagePath,
              isPreview: _preview,
            ),
          );
        },
        child: const Text('Kaydet'),
      ),
    ],
  );
}
