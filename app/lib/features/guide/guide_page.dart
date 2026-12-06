import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../data/guides.dart';
import '../../services/backend.dart';
import '../../services/lms.dart';
import '../../data/legal.dart';
import '../../widgets/brand.dart';
import '../legal/kvkk_page.dart';
import '../../widgets/public_scaffold.dart';

/// /rehber/:slug — ücretsiz rehber: ad, soyad, e-posta → PDF.
class GuidePage extends StatelessWidget {
  const GuidePage({super.key, required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context) {
    final g = guideBySlug(slug);
    if (g == null) {
      return PublicScaffold(
        children: [
          Padding(
            padding: const EdgeInsets.all(64),
            child: Center(
              child: Text('Rehber bulunamadı.', style: BrandText.heading()),
            ),
          ),
        ],
      );
    }
    final wide = MediaQuery.sizeOf(context).width >= 980;
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Brand.mercan,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            'ÜCRETSİZ REHBER · PDF',
            style: BrandText.label(color: Brand.beyaz, size: 12),
          ),
        ),
        const SizedBox(height: 20),
        Text(g.title, style: BrandText.logo(size: wide ? 58 : 40)),
        const SizedBox(height: 12),
        Text(g.tagline, style: BrandText.italic(size: wide ? 22 : 19)),
        const SizedBox(height: 18),
        Text(
          g.description,
          style: BrandText.body(size: 18, color: Brand.metin2),
        ),
        if (g.highlights.isNotEmpty) ...[
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final (i, (t, d)) in g.highlights.indexed)
                Container(
                  width: 180,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Brand.beyaz,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: Brand.golge,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PROGRAM 0${i + 1}',
                        style: BrandText.label(size: 11),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        t,
                        style: BrandText.heading(size: 18, color: Brand.mercan),
                      ),
                      Text(d, style: BrandText.body(size: 14)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ],
    );

    final cover = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: wide ? 360 : 260),
        child: Transform.rotate(
          angle: -0.03,
          child: Container(
            decoration: const BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Color(0x40202020),
                  blurRadius: 40,
                  offset: Offset(0, 20),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                AppConfig.media(g.cover),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => AspectRatio(
                  aspectRatio: 550 / 978,
                  child: Container(
                    color: Brand.kobalt,
                    padding: const EdgeInsets.all(24),
                    alignment: Alignment.center,
                    child: Text(
                      g.title,
                      style: BrandText.logo(size: 30, color: Brand.krem),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return PublicScaffold(
      children: [
        Container(
          color: Brand.krem,
          padding: EdgeInsets.symmetric(vertical: wide ? 72 : 32),
          child: MaxWidth(
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: cover),
                      const SizedBox(width: 48),
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            info,
                            const SizedBox(height: 32),
                            GuideForm(guide: g),
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      cover,
                      const SizedBox(height: 32),
                      info,
                      const SizedBox(height: 28),
                      GuideForm(guide: g),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

/// Ad, soyad, e-posta + KVKK onayı. Başarıda PDF'i açar.
class GuideForm extends StatefulWidget {
  const GuideForm({super.key, required this.guide});
  final Guide guide;

  @override
  State<GuideForm> createState() => _GuideFormState();
}

class _GuideFormState extends State<GuideForm> {
  final _form = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _honeypot = TextEditingController();
  bool _kvkk = false;
  bool _marketing = false;
  bool _busy = false;
  String? _error;
  Uri? _pdf;
  bool _done = false;

  @override
  void dispose() {
    for (final c in [_first, _last, _email, _honeypot]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (!_kvkk) {
      setState(
        () => _error = 'Devam etmek için aydınlatma metnini onaylamalısın.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final url = await context.lmsRead.requestGuide(
        slug: widget.guide.slug,
        firstName: _first.text.trim(),
        lastName: _last.text.trim(),
        email: _email.text.trim().toLowerCase(),
        marketingConsent: _marketing,
        honeypot: _honeypot.text,
      );
      setState(() {
        _pdf = url;
        _done = true;
      });
      if (url != null) await _open(url);
    } on AuthFailure catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(
        () => _error = 'Şu an gönderemedik. Lütfen birazdan tekrar dene.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _open(Uri url) => launchUrl(
    url,
    mode: LaunchMode.externalApplication,
    webOnlyWindowName: '_blank',
  );

  @override
  Widget build(BuildContext context) {
    if (_done) return _success();
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Brand.beyaz,
        borderRadius: BorderRadius.circular(28),
        boxShadow: Brand.golge,
      ),
      child: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Davetiyeni al', style: BrandText.logo(size: 28)),
              const SizedBox(height: 6),
              Text(
                'Bilgilerini bırak, rehber hemen açılsın.',
                style: BrandText.body(size: 15, color: Brand.metin2),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, c) {
                  final first = TextFormField(
                    controller: _first,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.givenName],
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Ad'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Adını yaz' : null,
                  );
                  final last = TextFormField(
                    controller: _last,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.familyName],
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Soyad'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Soyadını yaz' : null,
                  );
                  if (c.maxWidth < 420) {
                    return Column(
                      children: [first, const SizedBox(height: 12), last],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: first),
                      const SizedBox(width: 12),
                      Expanded(child: last),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                onFieldSubmitted: (_) => _submit(),
                decoration: const InputDecoration(labelText: 'E-posta'),
                validator: (v) =>
                    isValidEmail(v ?? '') ? null : 'Geçerli bir e-posta gir',
              ),
              // Bot tuzağı: kullanıcıya görünmez, botlar doldurur.
              Offstage(
                child: TextField(
                  controller: _honeypot,
                  decoration: const InputDecoration(labelText: 'Web sitesi'),
                ),
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _kvkk,
                onChanged: (v) => setState(() => _kvkk = v ?? false),
                title: Text(
                  'KVKK aydınlatma metnini okudum; ad, soyad ve e-postamın rehberin '
                  'gönderilmesi için işlenmesini onaylıyorum.',
                  style: BrandText.body(size: 13),
                ),
              ),
              const KvkkLink(),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _marketing,
                onChanged: (v) => setState(() => _marketing = v ?? false),
                title: Text(
                  '$marketingConsentText (İsteğe bağlı)',
                  style: BrandText.body(size: 13),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    _error!,
                    style: BrandText.body(color: Brand.mercan, size: 14),
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Brand.krem,
                        ),
                      )
                    : const Text('Rehberi aç'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _success() => Container(
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: Brand.kobalt,
      borderRadius: BorderRadius.circular(28),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'DAVETLİ: SEN',
          style: BrandText.label(color: Brand.limon, size: 13),
        ),
        const SizedBox(height: 10),
        Text(
          'Teşekkürler, ${_first.text.trim()}!',
          style: BrandText.logo(size: 32, color: Brand.krem),
        ),
        const SizedBox(height: 10),
        Text(
          _pdf != null
              ? 'Rehberin yeni sekmede açıldı. Açılmadıysa aşağıdaki butonu kullan; bağlantı 24 saat geçerli.'
              : 'Demo mod: talebin kaydedildi. Supabase bağlandığında PDF burada açılacak.',
          style: BrandText.body(color: Brand.krem, size: 16),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (_pdf != null)
              FilledButton.icon(
                onPressed: () => _open(_pdf!),
                style: FilledButton.styleFrom(
                  backgroundColor: Brand.limon,
                  foregroundColor: Brand.kobalt,
                ),
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('Rehberi aç'),
              ),
            OutlinedButton(
              onPressed: () => context.go('/kayit'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Brand.krem,
                side: const BorderSide(color: Brand.krem),
              ),
              child: const Text('Benim Hayatım’ı oluştur'),
            ),
          ],
        ),
      ],
    ),
  );
}
