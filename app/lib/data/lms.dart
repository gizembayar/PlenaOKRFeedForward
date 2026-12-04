import 'models.dart';

/// Eğitim platformu (LMS) veri modelleri.
///
/// Bir eğitim (kurs) sıralı derslerden oluşur. Ders türü video ya da PDF'tir.
/// Erişim iki yolla açılır:
///   1. Eğitimi tek seferlik satın almak (Stripe) → `enrollments` kaydı
///   2. Eğitimin dahil olduğu üyelik seviyesine sahip olmak (`includedInTier`)
/// `isPreview` dersler herkese açıktır (tanıtım dersi).

enum LessonKind {
  video('Video'),
  pdf('PDF');

  const LessonKind(this.label);
  final String label;

  static LessonKind fromId(String? id) => id == 'pdf' ? pdf : video;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.courseId,
    required this.position,
    required this.title,
    required this.kind,
    this.description,
    this.durationMinutes,
    this.storagePath,
    this.isPreview = false,
  });

  final String id;
  final String courseId;
  final int position;
  final String title;
  final LessonKind kind;
  final String? description;
  final int? durationMinutes;

  /// `course-media` bucket'ındaki dosya yolu (henüz yüklenmediyse null).
  final String? storagePath;
  final bool isPreview;

  bool get hasFile => storagePath != null && storagePath!.isNotEmpty;

  Lesson copyWith({
    int? position,
    String? title,
    LessonKind? kind,
    String? description,
    int? durationMinutes,
    String? storagePath,
    bool? isPreview,
  }) => Lesson(
    id: id,
    courseId: courseId,
    position: position ?? this.position,
    title: title ?? this.title,
    kind: kind ?? this.kind,
    description: description ?? this.description,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    storagePath: storagePath ?? this.storagePath,
    isPreview: isPreview ?? this.isPreview,
  );

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
    id: j['id'] as String,
    courseId: j['course_id'] as String,
    position: (j['position'] as num?)?.toInt() ?? 0,
    title: j['title'] as String? ?? '',
    kind: LessonKind.fromId(j['kind'] as String?),
    description: j['description'] as String?,
    durationMinutes: (j['duration_minutes'] as num?)?.toInt(),
    storagePath: j['storage_path'] as String?,
    isPreview: j['is_preview'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'course_id': courseId,
    'position': position,
    'title': title,
    'kind': kind.name,
    'description': description,
    'duration_minutes': durationMinutes,
    'storage_path': storagePath,
    'is_preview': isPreview,
  };
}

class Course {
  const Course({
    required this.id,
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.area,
    this.priceTry = 0,
    this.includedInTier,
    this.coverUrl,
    this.instructor,
    this.published = false,
    this.lessons = const [],
    this.outcomes = const [],
  });

  final String id;
  final String slug;
  final String title;
  final String subtitle;
  final String description;
  final CoolArea area;

  /// Tek seferlik satın alma fiyatı (TL). 0 = ücretsiz.
  final int priceTry;

  /// Bu üyelik seviyesi (ve üstü) eğitimi ücretsiz izler. null = sadece satın alma.
  final Tier? includedInTier;
  final String? coverUrl;
  final String? instructor;
  final bool published;
  final List<Lesson> lessons;

  /// "Bu eğitimde neler kazanacaksın?" maddeleri.
  final List<String> outcomes;

  bool get isFree => priceTry == 0;
  int get videoCount => lessons.where((l) => l.kind == LessonKind.video).length;
  int get pdfCount => lessons.where((l) => l.kind == LessonKind.pdf).length;
  int get totalMinutes =>
      lessons.fold(0, (sum, l) => sum + (l.durationMinutes ?? 0));

  String get summary {
    final parts = <String>[
      '${lessons.length} ders',
      if (totalMinutes > 0) '$totalMinutes dk',
      if (pdfCount > 0) '$pdfCount PDF',
    ];
    return parts.join(' • ');
  }

  Course copyWith({
    String? slug,
    String? title,
    String? subtitle,
    String? description,
    CoolArea? area,
    int? priceTry,
    Tier? includedInTier,
    bool clearIncludedTier = false,
    String? coverUrl,
    String? instructor,
    bool? published,
    List<Lesson>? lessons,
    List<String>? outcomes,
  }) => Course(
    id: id,
    slug: slug ?? this.slug,
    title: title ?? this.title,
    subtitle: subtitle ?? this.subtitle,
    description: description ?? this.description,
    area: area ?? this.area,
    priceTry: priceTry ?? this.priceTry,
    includedInTier: clearIncludedTier
        ? null
        : (includedInTier ?? this.includedInTier),
    coverUrl: coverUrl ?? this.coverUrl,
    instructor: instructor ?? this.instructor,
    published: published ?? this.published,
    lessons: lessons ?? this.lessons,
    outcomes: outcomes ?? this.outcomes,
  );

  factory Course.fromJson(Map<String, dynamic> j) {
    final lessons =
        ((j['lessons'] as List?) ?? const [])
            .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => a.position.compareTo(b.position));
    final tierId = j['included_in_tier'] as String?;
    return Course(
      id: j['id'] as String,
      slug: j['slug'] as String,
      title: j['title'] as String? ?? '',
      subtitle: j['subtitle'] as String? ?? '',
      description: j['description'] as String? ?? '',
      area: CoolArea.values.firstWhere(
        (a) => a.name == j['area'],
        orElse: () => CoolArea.me,
      ),
      priceTry: (j['price_try'] as num?)?.toInt() ?? 0,
      includedInTier: tierId == null ? null : Tier.fromId(tierId),
      coverUrl: j['cover_url'] as String?,
      instructor: j['instructor'] as String?,
      published: j['published'] as bool? ?? false,
      lessons: lessons,
      outcomes: ((j['outcomes'] as List?) ?? const []).cast<String>(),
    );
  }

  /// Veritabanına yazılacak alanlar (dersler ayrı tabloda).
  Map<String, dynamic> toRow() => {
    'id': id,
    'slug': slug,
    'title': title,
    'subtitle': subtitle,
    'description': description,
    'area': area.name,
    'price_try': priceTry,
    'included_in_tier': includedInTier?.id,
    'cover_url': coverUrl,
    'instructor': instructor,
    'published': published,
    'outcomes': outcomes,
  };
}

/// Türkçe karakterleri sadeleştirip URL'ye uygun kısa ad üretir.
String slugify(String input) {
  const map = {
    'ç': 'c',
    'ğ': 'g',
    'ı': 'i',
    'İ': 'i',
    'ö': 'o',
    'ş': 's',
    'ü': 'u',
    'Ç': 'c',
    'Ğ': 'g',
    'Ö': 'o',
    'Ş': 's',
    'Ü': 'u',
    'â': 'a',
    'î': 'i',
    'û': 'u',
  };
  final s = input.split('').map((c) => map[c] ?? c).join().toLowerCase();
  return s
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}

/// Demo modda gösterilen örnek eğitimler. Gerçek ortamda Supabase'den gelir.
/// Demo videosu: Flutter'ın herkese açık örnek klibi (yalnızca oynatıcıyı göstermek için).
const demoVideoUrl =
    'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4';

final demoCourses = <Course>[
  Course(
    id: 'c-yeni-sezon',
    slug: 'hayatimin-yeni-sezonu',
    title: 'Hayatımın Yeni Sezonu',
    subtitle: 'Boşanmadan sonra kendi senaryonu yeniden yazmak',
    description:
        'Boşanma bir son değil, bir sezon finali. Bu eğitim; kimlik, değerler ve '
        'istekler üzerinden yeni bir sen tasarlamana eşlik eder. Kısa videolar, '
        'yazma egzersizleri ve 90 günlük bir eylem planı.',
    area: CoolArea.me,
    priceTry: 790,
    includedInTier: Tier.cool,
    instructor: 'NOT DUL, BUT COOL. ekibi',
    published: true,
    outcomes: [
      'Geride bıraktığın sezonu suçlamadan kapatmak',
      'Değerlerini ve isteklerini netleştirmek',
      'Kendine ait bir gün ve hafta tasarlamak',
      'İlk 90 gün için uygulanabilir bir plan',
    ],
    lessons: const [
      Lesson(
        id: 'l1',
        courseId: 'c-yeni-sezon',
        position: 1,
        title: 'Sezon finali: Neyi geride bırakıyorum?',
        kind: LessonKind.video,
        durationMinutes: 9,
        isPreview: true,
        storagePath: 'demo',
      ),
      Lesson(
        id: 'l2',
        courseId: 'c-yeni-sezon',
        position: 2,
        title: 'Değerlerim ve isteklerim',
        kind: LessonKind.video,
        durationMinutes: 12,
        storagePath: 'demo',
      ),
      Lesson(
        id: 'l3',
        courseId: 'c-yeni-sezon',
        position: 3,
        title: 'Çalışma kitapçığı: Değerler haritası',
        kind: LessonKind.pdf,
        storagePath: 'demo',
      ),
      Lesson(
        id: 'l4',
        courseId: 'c-yeni-sezon',
        position: 4,
        title: 'Kendime ait bir gün tasarlamak',
        kind: LessonKind.video,
        durationMinutes: 11,
        storagePath: 'demo',
      ),
      Lesson(
        id: 'l5',
        courseId: 'c-yeni-sezon',
        position: 5,
        title: 'Yeni benim ilk 90 günü',
        kind: LessonKind.video,
        durationMinutes: 14,
        storagePath: 'demo',
      ),
      Lesson(
        id: 'l6',
        courseId: 'c-yeni-sezon',
        position: 6,
        title: '90 günlük plan şablonu',
        kind: LessonKind.pdf,
        storagePath: 'demo',
      ),
    ],
  ),
  Course(
    id: 'c-ekonomik',
    slug: 'ekonomik-ozgurlugum',
    title: 'Ekonomik Özgürlüğüm',
    subtitle: 'Kendi bütçeni kurmak için sade ve uygulanabilir rehber',
    description:
        'Tek gelirli bir hayata geçişte bütçe, birikim ve finansal okuryazarlığın '
        'temelleri. Yatırım danışmanlığı değildir; kendi kararlarını verebilmen için '
        'araçlar sunar.',
    area: CoolArea.future,
    priceTry: 590,
    includedInTier: Tier.icon,
    instructor: 'Konuk eğitmen',
    published: true,
    outcomes: [
      'Gelir-gider tablonu 1 saatte kurmak',
      'Acil durum fonu hedefi belirlemek',
      'Finansal kararlar için kendi kontrol listen',
    ],
    lessons: const [
      Lesson(
        id: 'e1',
        courseId: 'c-ekonomik',
        position: 1,
        title: 'Paranla barışmak',
        kind: LessonKind.video,
        durationMinutes: 8,
        isPreview: true,
        storagePath: 'demo',
      ),
      Lesson(
        id: 'e2',
        courseId: 'c-ekonomik',
        position: 2,
        title: 'Bütçe tablosu (PDF + şablon)',
        kind: LessonKind.pdf,
        storagePath: 'demo',
      ),
      Lesson(
        id: 'e3',
        courseId: 'c-ekonomik',
        position: 3,
        title: 'Acil durum fonu',
        kind: LessonKind.video,
        durationMinutes: 10,
        storagePath: 'demo',
      ),
    ],
  ),
  Course(
    id: 'c-kariyer',
    slug: 'kariyere-donus',
    title: 'Kariyere Dönüş',
    subtitle: 'Aradaki yılları bir boşluk değil, bir deneyim olarak anlatmak',
    description:
        'CV, LinkedIn profili ve mülakat hikâyen. Yıllar sonra iş hayatına dönen '
        'ya da yön değiştirmek isteyen kadınlar için adım adım program.',
    area: CoolArea.future,
    priceTry: 690,
    instructor: 'Konuk eğitmen',
    published: true,
    outcomes: [
      'Güçlü yönlerini net cümlelere dökmek',
      'CV ve LinkedIn profilini yenilemek',
      'Mülakatta “aradaki yıllar” sorusuna hazır olmak',
    ],
    lessons: const [
      Lesson(
        id: 'k1',
        courseId: 'c-kariyer',
        position: 1,
        title: 'Hikâyem bir boşluk değil',
        kind: LessonKind.video,
        durationMinutes: 10,
        isPreview: true,
        storagePath: 'demo',
      ),
      Lesson(
        id: 'k2',
        courseId: 'c-kariyer',
        position: 2,
        title: 'CV şablonu ve örnekler',
        kind: LessonKind.pdf,
        storagePath: 'demo',
      ),
      Lesson(
        id: 'k3',
        courseId: 'c-kariyer',
        position: 3,
        title: 'Mülakat provası',
        kind: LessonKind.video,
        durationMinutes: 13,
        storagePath: 'demo',
      ),
    ],
  ),
];
