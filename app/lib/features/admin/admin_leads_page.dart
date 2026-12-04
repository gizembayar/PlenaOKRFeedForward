import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../data/guides.dart';
import '../../services/backend.dart';
import '../../services/download/download.dart';
import '../../services/lms.dart';
import '../../widgets/brand.dart';
import 'admin_page.dart';

/// /admin/talepler — rehber talepleri (ad, soyad, e-posta) ve rehber PDF'i.
class AdminLeadsPage extends StatefulWidget {
  const AdminLeadsPage({super.key});

  @override
  State<AdminLeadsPage> createState() => _AdminLeadsPageState();
}

class _AdminLeadsPageState extends State<AdminLeadsPage> {
  List<Lead>? _leads;
  String? _error;
  String _q = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final l = await context.lmsRead.listLeads();
      if (mounted) setState(() => _leads = l);
    } catch (e) {
      if (mounted) setState(() => _error = 'Talepler yüklenemedi: $e');
    }
  }

  List<Lead> get _filtered {
    final q = _q.trim().toLowerCase();
    final all = _leads ?? const [];
    if (q.isEmpty) return all;
    return all
        .where(
          (l) => l.fullName.toLowerCase().contains(q) || l.email.contains(q),
        )
        .toList();
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _export() async {
    final leads = _filtered;
    if (leads.isEmpty) return _snack('Dışa aktarılacak talep yok.');
    final csv = leadsToCsv(leads);
    final now = DateTime.now();
    final name =
        'rehber-talepleri-${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}.csv';
    if (!downloadText(name, csv)) {
      await Clipboard.setData(ClipboardData(text: csv));
      _snack('Liste panoya kopyalandı.');
    }
  }

  Future<void> _copyEmails() async {
    final emails = _filtered.map((l) => l.email).toSet().join(', ');
    await Clipboard.setData(ClipboardData(text: emails));
    _snack('${_filtered.length} e-posta panoya kopyalandı.');
  }

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year} '
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final leads = _filtered;
    final consented = (_leads ?? const [])
        .where((l) => l.marketingConsent)
        .length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rehber talepleri'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 64),
        children: [
          MaxWidth(
            width: 1000,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionLabel('Rehber dosyaları'),
                for (final g in guides) _GuideFileCard(guide: g),
                SectionLabel(
                  'Talepler',
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      TextButton.icon(
                        onPressed: _copyEmails,
                        icon: const Icon(Icons.copy, size: 18),
                        label: const Text('E-postaları kopyala'),
                      ),
                      FilledButton.icon(
                        onPressed: _export,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                        ),
                        icon: const Icon(Icons.download, size: 18),
                        label: const Text('Excel / CSV indir'),
                      ),
                    ],
                  ),
                ),
                if (_leads != null)
                  Row(
                    children: [
                      _Stat('${_leads!.length}', 'toplam talep', Brand.limon),
                      const SizedBox(width: 12),
                      _Stat(
                        '$consented',
                        'e-posta izni veren',
                        Brand.kobaltSoft,
                      ),
                    ],
                  ),
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Ad, soyad ya da e-posta ara',
                  ),
                  onChanged: (v) => setState(() => _q = v),
                ),
                const SizedBox(height: 16),
                if (_error != null)
                  Text(_error!, style: BrandText.body(color: Brand.mercan))
                else if (_leads == null)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (leads.isEmpty)
                  CoolCard(
                    child: Text('Henüz talep yok.', style: BrandText.body()),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      color: Brand.beyaz,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: Brand.golge,
                    ),
                    child: Column(
                      children: [
                        for (final (i, l) in leads.indexed) ...[
                          if (i > 0)
                            const Divider(height: 1, color: Brand.cizgi),
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 4,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: Brand.krem,
                              foregroundColor: Brand.kobalt,
                              child: Text(
                                l.firstName.isEmpty
                                    ? '?'
                                    : l.firstName[0].toUpperCase(),
                              ),
                            ),
                            title: Text(
                              l.fullName,
                              style: BrandText.body(size: 15)
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                            subtitle: SelectableText(
                              l.email,
                              style: BrandText.body(
                                size: 14,
                                color: Brand.metin2,
                              ),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  _date(l.createdAt),
                                  style: BrandText.body(
                                    size: 13,
                                    color: Brand.metin2,
                                  ),
                                ),
                                if (l.marketingConsent)
                                  Text(
                                    'E-posta izni ✓',
                                    style: BrandText.label(size: 11),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  'Toplu e-posta gönderiminde yalnızca “e-posta izni” verenlere ticari ileti '
                  'gönderebilirsin (6563 sayılı Kanun / İYS).',
                  style: BrandText.body(size: 13, color: Brand.metin2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label, this.color);
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: BrandText.logo(size: 30)),
          Text(label, style: BrandText.body(size: 13)),
        ],
      ),
    ),
  );
}

class _GuideFileCard extends StatefulWidget {
  const _GuideFileCard({required this.guide});
  final Guide guide;

  @override
  State<_GuideFileCard> createState() => _GuideFileCardState();
}

class _GuideFileCardState extends State<_GuideFileCard> {
  bool? _hasFile;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    context.lmsRead
        .guideHasFile(widget.guide.slug)
        .then((v) {
          if (mounted) setState(() => _hasFile = v);
        })
        .catchError((_) {
          if (mounted) setState(() => _hasFile = false);
        });
  }

  Future<void> _upload() async {
    final lms = context.lmsRead;
    final messenger = ScaffoldMessenger.of(context);
    final picked = await pickFile(context, extensions: ['pdf']);
    if (picked == null) return;
    setState(() => _busy = true);
    try {
      await lms.uploadGuidePdf(
        widget.guide.slug,
        bytes: picked.$2,
        title: widget.guide.title,
      );
      setState(() => _hasFile = true);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Rehber PDF’i yüklendi. Form artık çalışıyor.'),
        ),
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
    final ready = _hasFile ?? false;
    return CoolCard(
      color: Brand.beyaz,
      child: Row(
        children: [
          Icon(
            ready ? Icons.check_circle : Icons.picture_as_pdf_outlined,
            color: ready ? Brand.kobalt : Brand.mercan,
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.guide.title, style: BrandText.heading(size: 17)),
                const SizedBox(height: 4),
                Text(
                  _hasFile == null
                      ? 'Kontrol ediliyor…'
                      : ready
                      ? 'PDF yüklü · notdulbutcool.com/rehber/${widget.guide.slug}'
                      : 'PDF henüz yüklenmedi — form çalışmaz. PDF’i yükle.',
                  style: BrandText.body(size: 14, color: Brand.metin2),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: _busy ? null : _upload,
            icon: const Icon(Icons.upload, size: 18),
            label: Text(
              _busy ? 'Yükleniyor…' : (ready ? 'Değiştir' : 'PDF yükle'),
            ),
          ),
        ],
      ),
    );
  }
}
