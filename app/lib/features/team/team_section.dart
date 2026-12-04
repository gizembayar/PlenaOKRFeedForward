import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../data/team.dart';
import '../../widgets/brand.dart';
import '../../widgets/public_scaffold.dart';

/// Ana sayfadaki ve /biz-kimiz sayfasındaki ekip bölümü.
class TeamSection extends StatelessWidget {
  const TeamSection({super.key, this.showLink = true});
  final bool showLink;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return MaxWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 28, height: 3, color: Brand.mercan),
              const SizedBox(width: 10),
              Text(
                'BİZ KİMİZ',
                style: BrandText.label(color: Brand.mercan, size: 13),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Birimizin hayali,\ndiğerimizin uzmanlığı.',
            style: BrandText.logo(size: wide ? 46 : 34),
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(
              'Biz bu ihtimaller için bir masa kuruyoruz. Her şeyi bir anda değiştirmek '
              'gerekmiyor; bazen küçük bir rezervasyon, bir kurs kaydı ya da ilk defa '
              'girdiğimiz bir kapı yeterli bir başlangıç.',
              style: BrandText.body(size: 18, color: Brand.metin2),
            ),
          ),
          const SizedBox(height: 40),
          LayoutBuilder(
            builder: (context, c) {
              final two = c.maxWidth >= 860;
              final cards = [for (final m in team) _MemberCard(m)];
              if (!two) {
                return Column(
                  children: [
                    for (final card in cards)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: card,
                      ),
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(width: 24),
                      Expanded(child: cards[i]),
                    ],
                  ],
                ),
              );
            },
          ),
          if (showLink) ...[
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => context.go('/biz-kimiz'),
              child: const Text('Hikâyemizi oku'),
            ),
          ],
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard(this.m);
  final TeamMember m;

  Widget _roleChip() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: Brand.limon,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(m.role.trUpper, style: BrandText.label(size: 11)),
  );

  Widget _initials() => Container(
    color: Brand.kobalt,
    alignment: Alignment.center,
    child: Text(m.initials, style: BrandText.logo(size: 72, color: Brand.krem)),
  );

  Widget _coverPhoto() => Stack(
    fit: StackFit.expand,
    children: [
      Image.network(
        AppConfig.media(m.photo),
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => _initials(),
      ),
      Positioned(left: 20, bottom: 20, child: _roleChip()),
    ],
  );

  /// Küçük, üzerinde yazı olan kart görseli: büyütmeden poster gibi.
  Widget _posterPhoto() => Container(
    color: Brand.kobalt,
    child: Stack(
      children: [
        const Positioned(right: -50, top: -50, child: Dot(200, Brand.limon)),
        const Positioned(left: -30, bottom: -40, child: Dot(140, Brand.mercan)),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Transform.rotate(
              angle: -0.035,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 300),
                decoration: const BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x55202020),
                      blurRadius: 30,
                      offset: Offset(0, 14),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: AspectRatio(
                    aspectRatio: 270 / 338,
                    child: Image.network(
                      AppConfig.media(m.photo),
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.medium,
                      errorBuilder: (_, _, _) => _initials(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(left: 20, bottom: 20, child: _roleChip()),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Brand.beyaz,
        borderRadius: BorderRadius.circular(28),
        boxShadow: Brand.golge,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 4 / 5,
            child: m.photoIsCard ? _posterPhoto() : _coverPhoto(),
          ),
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.name, style: BrandText.logo(size: 32)),
                const SizedBox(height: 10),
                Text(m.bio, style: BrandText.body(size: 16)),
                if (m.facts.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final f in m.facts)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Brand.krem,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(f, style: BrandText.body(size: 13)),
                        ),
                    ],
                  ),
                ],
                if (m.quote != null) ...[
                  const SizedBox(height: 18),
                  Text('“${m.quote}”', style: BrandText.italic(size: 20)),
                ],
                if (m.gallery.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      for (var i = 0; i < m.gallery.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: AspectRatio(
                              aspectRatio: 270 / 338,
                              child: Image.network(
                                AppConfig.media(m.gallery[i]),
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    Container(color: Brand.krem),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// /biz-kimiz
class TeamPage extends StatelessWidget {
  const TeamPage({super.key});

  @override
  Widget build(BuildContext context) => PublicScaffold(
    children: [
      const SizedBox(height: 64),
      const TeamSection(showLink: false),
      const SizedBox(height: 72),
      MaxWidth(
        child: Container(
          padding: const EdgeInsets.all(36),
          decoration: BoxDecoration(
            color: Brand.kobalt,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'NEDEN BU MASA?',
                style: BrandText.label(color: Brand.limon, size: 13),
              ),
              const SizedBox(height: 14),
              Text(
                'Sadece medeni hâlim değişti.\nHayatım hâlâ benim.',
                style: BrandText.logo(size: 36, color: Brand.krem),
              ),
              const SizedBox(height: 16),
              Text(
                'Üstelik bunları tek başımıza yapmak zorunda da değiliz. Birimizin hayali, '
                'diğerimizin uzmanlığı. Birimizin ihtiyacı, diğerimizin fırsatı.',
                style: BrandText.body(color: Brand.krem, size: 18),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () =>
                    context.go('/rehber/kendime-bir-hayat-borcluyum'),
                style: FilledButton.styleFrom(
                  backgroundColor: Brand.limon,
                  foregroundColor: Brand.kobalt,
                ),
                child: const Text('Ücretsiz rehberi al'),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
