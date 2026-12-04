import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/lms.dart';
import '../../data/models.dart';
import '../../services/backend.dart';
import '../../services/lms.dart';
import '../../widgets/brand.dart';
import '../lms/course_widgets.dart';

/// Supabase Storage dosya sınırı: ücretsiz planda 50 MB.
/// Pro planda proje ayarlarından artırılabilir (Storage → Settings).
const maxUploadMb = int.fromEnvironment('MAX_UPLOAD_MB', defaultValue: 50);

/// Dosya seçer; boyut sınırını aşarsa kullanıcıyı uyarır.
Future<(String, Uint8List)?> pickFile(
  BuildContext context, {
  required List<String> extensions,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final files = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: extensions,
  );
  if (files.isEmpty) return null;
  final f = files.first;
  final size = f.lengthSync() ?? await f.length() ?? 0;
  if (size > maxUploadMb * 1024 * 1024) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Dosya ${(size / 1024 / 1024).toStringAsFixed(0)} MB. Sınır $maxUploadMb MB — '
          'videoyu sıkıştır ya da Supabase dosya sınırını artır.',
        ),
      ),
    );
    return null;
  }
  return (f.name, await f.readAsBytes());
}

/// /admin — içerik yönetimi.
class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  Future<void> _newCourse(BuildContext context) async {
    final lms = context.lmsRead;
    final title = await promptText(
      context,
      title: 'Yeni eğitim',
      label: 'Eğitim adı',
    );
    if (title == null || title.trim().isEmpty) return;
    final c = Course(
      id: Lms.newId(),
      slug: slugify(title),
      title: title.trim(),
      subtitle: '',
      description: '',
      area: CoolArea.me,
    );
    await lms.saveCourse(c);
    if (context.mounted) context.push('/admin/egitim/${c.id}');
  }

  @override
  Widget build(BuildContext context) {
    final lms = context.lms;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yönetim paneli'),
        actions: [
          TextButton.icon(
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.public),
            label: const Text('Siteye dön'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _newCourse(context),
        backgroundColor: Brand.kobalt,
        foregroundColor: Brand.krem,
        icon: const Icon(Icons.add),
        label: const Text('Yeni eğitim'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 120),
        children: [
          MaxWidth(
            width: 960,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (lms.isDemo)
                  Container(
                    margin: const EdgeInsets.only(top: 16),
                    padding: const EdgeInsets.all(14),
                    color: Brand.limonSoft,
                    child: Text(
                      'Demo mod: değişiklikler kaydedilmez, dosya yüklenmez. '
                      'Supabase bağlandığında her şey kalıcı olur.',
                      style: BrandText.body(size: 14),
                    ),
                  ),
                const SectionLabel('Ücretsiz rehber'),
                CoolCard(
                  color: Brand.limon,
                  border: false,
                  onTap: () => context.push('/admin/talepler'),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.mark_email_unread_outlined,
                        color: Brand.kobalt,
                        size: 30,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rehber talepleri ve e-posta listesi',
                              style: BrandText.heading(size: 17),
                            ),
                            Text(
                              'Ad, soyad ve e-postalar · Excel/CSV indir · rehber PDF’ini yükle',
                              style: BrandText.body(size: 14),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Brand.kobalt),
                    ],
                  ),
                ),
                const SectionLabel('Ana sayfa videosu'),
                const _HeroVideoCard(),
                SectionLabel('Eğitimler (${lms.courses.length})'),
                if (lms.courses.isEmpty)
                  Text(
                    'Henüz eğitim yok. “Yeni eğitim” ile başla.',
                    style: BrandText.body(),
                  )
                else
                  for (final c in lms.courses)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CoolCard(
                        color: Brand.beyaz,
                        padding: const EdgeInsets.all(12),
                        onTap: () => context.push('/admin/egitim/${c.id}'),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 120,
                              child: CourseCover(c, radius: 12, titleSize: 12),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.title,
                                    style: BrandText.heading(size: 18),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${c.summary} · ${c.isFree ? 'Ücretsiz' : formatTry(c.priceTry)}',
                                    style: BrandText.body(
                                      size: 14,
                                      color: Brand.metin2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: c.published ? Brand.kobalt : Brand.cizgi,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                c.published ? 'YAYINDA' : 'TASLAK',
                                style: BrandText.label(
                                  color: c.published ? Brand.krem : Brand.siyah,
                                  size: 11,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.chevron_right,
                              color: Brand.kobalt,
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroVideoCard extends StatefulWidget {
  const _HeroVideoCard();

  @override
  State<_HeroVideoCard> createState() => _HeroVideoCardState();
}

class _HeroVideoCardState extends State<_HeroVideoCard> {
  bool _busy = false;

  Future<void> _upload() async {
    final lms = context.lmsRead;
    final messenger = ScaffoldMessenger.of(context);
    final picked = await pickFile(context, extensions: ['mp4', 'webm']);
    if (picked == null) return;
    setState(() => _busy = true);
    try {
      await lms.uploadHeroVideo(fileName: picked.$1, bytes: picked.$2);
      messenger.showSnackBar(
        const SnackBar(content: Text('Ana sayfa videosu güncellendi.')),
      );
    } on AuthFailure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Yükleme başarısız: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final custom = context.lms.hasCustomHeroVideo;
    final url = custom ? context.lms.heroVideoUrl : null;
    return CoolCard(
      color: Brand.beyaz,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            url == null
                ? 'Şu an sitedeki tanıtım videosu (Gizem) oynuyor. Yeni video yüklersen onun yerine geçer.'
                : 'Video yayında.',
            style: BrandText.body(),
          ),
          const SizedBox(height: 6),
          Text(
            'İpucu: 10–30 sn, dikey ya da kare (4:5), sessiz izlenince de anlaşılır, '
            'MP4 (H.264) ve 20 MB altı ideal.',
            style: BrandText.body(size: 13, color: Brand.metin2),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: _busy ? null : _upload,
                icon: _busy
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Brand.krem,
                        ),
                      )
                    : const Icon(Icons.upload),
                label: Text(
                  _busy
                      ? 'Yükleniyor…'
                      : (url == null ? 'Video yükle' : 'Videoyu değiştir'),
                ),
              ),
              if (url != null)
                OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => context.lmsRead.clearHeroVideo(),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Kaldır'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Basit metin giriş diyaloğu.
Future<String?> promptText(
  BuildContext context, {
  required String title,
  required String label,
  String initial = '',
}) {
  final ctrl = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        decoration: InputDecoration(labelText: label),
        onSubmitted: (v) => Navigator.pop(c, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, ctrl.text),
          child: const Text('Tamam'),
        ),
      ],
    ),
  );
}
