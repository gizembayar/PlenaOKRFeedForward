/// "Biz kimiz" — kurucu ekip. Metinler ve görseller buradan güncellenir.
/// Görseller: app/web/media/ekip/
class TeamMember {
  const TeamMember({
    required this.name,
    required this.role,
    required this.photo,
    required this.bio,
    this.facts = const [],
    this.quote,
    this.gallery = const [],
    this.photoIsCard = false,
  });

  /// Fotoğraf hazır bir Instagram kartıysa (üzerinde yazı var, küçük boyut)
  /// tam genişliğe büyütülmez; çerçeveli poster olarak gösterilir.
  final bool photoIsCard;

  final String name;
  final String role;

  /// `media/` altındaki dosya yolu.
  final String photo;
  final String bio;
  final List<String> facts;
  final String? quote;
  final List<String> gallery;

  String get initials => name
      .split(' ')
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0])
      .join();
}

const team = <TeamMember>[
  TeamMember(
    name: 'Gizem Güneşdoğdu',
    role: 'Kurucu Ortak',
    photo: 'ekip/gizem-1.jpg',
    photoIsCard: true,
    bio:
        'Teknoloji şirketinde genel müdür yardımcısı ve ortak. İki çocuk annesi. '
        'Hafta içi toplantı, hafta sonu dağ.',
    facts: [
      'Teknoloji şirketinde GMY ve ortak',
      'İki çocuk annesi',
      '23 yıldır sporun içinde',
      'Koşu, muay thai, yarışmacı ruh',
    ],
    quote: 'Bahane yok, mükemmellik de yok.',
    gallery: [
      'ekip/gizem-2.jpg',
      'ekip/gizem-3.jpg',
      'ekip/gizem-4.jpg',
      'ekip/gizem-5.jpg',
    ],
  ),
  TeamMember(
    name: 'Derya Billur Erez',
    role: 'NLP ve Davranış Gelişimi Uzmanı',
    photo: 'ekip/derya-billur-erez.jpg',
    bio:
        'NLP ve davranış gelişimi uzmanı. Programlarımızın uzmanlık tarafında; '
        'değişimi küçük, uygulanabilir adımlara dönüştürmeye odaklanır.',
    facts: ['NLP uzmanı', 'Davranış gelişimi uzmanı'],
  ),
];
