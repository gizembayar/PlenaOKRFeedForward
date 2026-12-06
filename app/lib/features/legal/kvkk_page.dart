import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/legal.dart';
import '../../widgets/brand.dart';
import '../../widgets/public_scaffold.dart';

/// Aydınlatma metninin gövdesi (sayfada ve açılır pencerede ortak).
class KvkkBody extends StatelessWidget {
  const KvkkBody({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final sections = kvkkSections();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Son güncelleme: $kvkkUpdated',
          style: BrandText.body(size: 13, color: Brand.metin2),
        ),
        for (final s in sections) ...[
          SizedBox(height: compact ? 18 : 28),
          Text(s.title, style: BrandText.heading(size: compact ? 17 : 21)),
          const SizedBox(height: 8),
          for (final p in s.paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(p, style: BrandText.body(size: compact ? 14 : 16)),
            ),
          for (final b in s.bullets) Bullet(b),
        ],
        SizedBox(height: compact ? 18 : 28),
        Text(
          'Ticari elektronik ileti onayı',
          style: BrandText.heading(size: compact ? 17 : 21),
        ),
        const SizedBox(height: 8),
        Text(
          marketingConsentText,
          style: BrandText.body(size: compact ? 14 : 16),
        ),
      ],
    );
  }
}

/// /kvkk — KVKK aydınlatma metni.
class KvkkPage extends StatelessWidget {
  const KvkkPage({super.key});

  @override
  Widget build(BuildContext context) => PublicScaffold(
    children: [
      const SizedBox(height: 56),
      MaxWidth(
        width: 820,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('KVKK', style: BrandText.label(color: Brand.mercan, size: 13)),
            const SizedBox(height: 10),
            Text(
              'Kişisel Verilerin Korunması Aydınlatma Metni',
              style: BrandText.logo(size: 40),
            ),
            const SizedBox(height: 12),
            Text(
              'Verilerin bizim için emanet. Neyi, neden ve ne kadar süre tuttuğumuzu sade bir dille anlatıyoruz.',
              style: BrandText.italic(size: 18),
            ),
            const SizedBox(height: 12),
            const KvkkBody(),
          ],
        ),
      ),
    ],
  );
}

/// Formdan ayrılmadan metni okutmak için açılır pencere.
Future<void> showKvkk(BuildContext context) => showDialog<void>(
  context: context,
  builder: (c) => Dialog(
    insetPadding: const EdgeInsets.all(16),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720, maxHeight: 720),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'KVKK Aydınlatma Metni',
                    style: BrandText.heading(size: 20),
                  ),
                ),
                IconButton(
                  tooltip: 'Kapat',
                  onPressed: () => Navigator.pop(c),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Brand.cizgi),
          const Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: KvkkBody(compact: true),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('Okudum'),
              ),
            ),
          ),
        ],
      ),
    ),
  ),
);

/// Onay kutularının altına konan "metni oku" bağlantısı.
class KvkkLink extends StatelessWidget {
  const KvkkLink({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: () => showKvkk(context),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        visualDensity: VisualDensity.compact,
      ),
      icon: const Icon(Icons.description_outlined, size: 18),
      label: const Text('KVKK aydınlatma metnini oku'),
    ),
  );
}
