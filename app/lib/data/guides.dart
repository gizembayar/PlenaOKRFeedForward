/// Ad, soyad ve e-posta karşılığında verilen ücretsiz rehberler (lead magnet).
class Guide {
  const Guide({
    required this.slug,
    required this.title,
    required this.tagline,
    required this.description,
    required this.cover,
    this.highlights = const [],
    this.pages,
  });

  final String slug;
  final String title;
  final String tagline;
  final String description;

  /// `media/` altındaki kapak görseli.
  final String cover;
  final List<(String, String)> highlights;
  final int? pages;
}

const guides = <Guide>[
  Guide(
    slug: 'kendime-bir-hayat-borcluyum',
    title: 'Kendime Bir Hayat Borçluyum.',
    tagline: 'Ertelenmiş hayaller, henüz yaşanmamış deneyimler.',
    description:
        'Kendinle 7 randevu. Hayatınla yeniden tanışmak için. Her biri 5–10 dakika — '
        'bir çay demlenene kadar. Bu bir ödev değil, bir davet. Davetli: sen.',
    cover: 'rehber-kapak.jpg',
    pages: 45,
    highlights: [
      ('Arşiv', 'Ertelenmiş hayatların'),
      ('Üç hayat', 'Kaç hayatın olabilir?'),
      ('50 İlk', 'Hiç denemediklerin'),
    ],
  ),
];

Guide? guideBySlug(String slug) {
  for (final g in guides) {
    if (g.slug == slug) return g;
  }
  return null;
}

/// Rehber talebi (yönetim panelindeki liste).
class Lead {
  const Lead({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.guideSlug,
    required this.createdAt,
    this.marketingConsent = false,
    this.requestCount = 1,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String guideSlug;
  final DateTime createdAt;
  final bool marketingConsent;
  final int requestCount;

  String get fullName => '$firstName $lastName'.trim();

  factory Lead.fromJson(Map<String, dynamic> j) => Lead(
    firstName: j['first_name'] as String? ?? '',
    lastName: j['last_name'] as String? ?? '',
    email: j['email'] as String? ?? '',
    guideSlug: j['guide_slug'] as String? ?? '',
    createdAt:
        DateTime.tryParse(j['created_at'] as String? ?? '')?.toLocal() ??
        DateTime.now(),
    marketingConsent: j['marketing_consent'] as bool? ?? false,
    requestCount: (j['request_count'] as num?)?.toInt() ?? 1,
  );
}

final _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
bool isValidEmail(String v) => _emailRe.hasMatch(v.trim());

/// Excel'in Türkçe ayarlarında doğru açılan CSV (noktalı virgül + UTF-8 BOM).
String leadsToCsv(List<Lead> leads) {
  String q(String v) => '"${v.replaceAll('"', '""')}"';
  final b = StringBuffer('\uFEFF');
  b.writeln(
    [
      'Ad',
      'Soyad',
      'E-posta',
      'Rehber',
      'Tarih',
      'E-posta izni',
      'Talep sayısı',
    ].map(q).join(';'),
  );
  for (final l in leads) {
    final d = l.createdAt;
    final date =
        '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year} '
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    b.writeln(
      [
        l.firstName,
        l.lastName,
        l.email,
        l.guideSlug,
        date,
        l.marketingConsent ? 'Evet' : 'Hayır',
        '${l.requestCount}',
      ].map(q).join(';'),
    );
  }
  return b.toString();
}
