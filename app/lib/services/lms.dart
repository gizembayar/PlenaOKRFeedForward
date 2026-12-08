import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../core/config.dart';
import '../data/course_catalog.dart';
import '../data/guides.dart';
import '../data/lms.dart';
import '../data/models.dart';
import 'backend.dart';
import 'session.dart';

/// Eğitim platformu durumu: katalog, satın alınanlar, tamamlanan dersler,
/// yönetici işlemleri. Supabase yoksa demo verisiyle çalışır.
class Lms extends ChangeNotifier {
  Lms(this.session) {
    session.addListener(_onSession);
    _lastUser = session.user?.id;
    refresh();
  }

  final Session session;
  String? _lastUser;

  bool get isDemo => session.backend.isDemo;
  sb.SupabaseClient get _db => sb.Supabase.instance.client;

  List<Course> _courses = [];
  Set<String> _enrolled = {};
  Set<String> _completed = {};
  bool _loading = true;
  String? _error;
  String? _heroVideoUrl;

  /// Ana sayfa videosu. Öncelik: panelden yüklenen → HERO_VIDEO_URL →
  /// sitede gelen tanıtım videosu (app/web/media/gizem-tanitim.mp4).
  String get heroVideoUrl =>
      _heroVideoUrl ??
      (AppConfig.heroVideoUrl.isEmpty
          ? AppConfig.media('gizem-tanitim.mp4')
          : AppConfig.heroVideoUrl);

  /// Panelden özel bir video yüklendi mi?
  bool get hasCustomHeroVideo => _heroVideoUrl != null;

  List<Course> get courses => _courses;
  List<Course> get publishedCourses =>
      _courses.where((c) => c.published).toList();
  bool get loading => _loading;
  String? get error => _error;
  bool isCompleted(String lessonId) => _completed.contains(lessonId);

  Course? bySlug(String slug) {
    for (final c in _courses) {
      if (c.slug == slug) return c;
    }
    return null;
  }

  Course? byId(String id) {
    for (final c in _courses) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Eğitimin tamamına erişim: satın alma, üyelik kapsamı, ücretsiz ya da yönetici.
  bool hasAccess(Course c) =>
      // Gerçek yönetici bayrağı: demo modda herkes paneli görür ama satın alma akışı gerçekçi kalır.
      (session.user?.isAdmin ?? false) ||
      c.isFree ||
      _enrolled.contains(c.id) ||
      (c.includedInTier != null && session.tier.includes(c.includedInTier!));

  bool isPurchased(Course c) => _enrolled.contains(c.id);
  bool canOpen(Course c, Lesson l) => l.isPreview || hasAccess(c);

  /// Erişilebilen eğitimler ("Eğitimlerim").
  List<Course> get myCourses => publishedCourses
      .where(
        (c) =>
            _enrolled.contains(c.id) ||
            (c.includedInTier != null &&
                session.tier.includes(c.includedInTier!)),
      )
      .toList();

  double progressOf(Course c) {
    if (c.lessons.isEmpty) return 0;
    return c.lessons.where((l) => _completed.contains(l.id)).length /
        c.lessons.length;
  }

  Lesson? nextLesson(Course c) {
    for (final l in c.lessons) {
      if (!_completed.contains(l.id)) return l;
    }
    return c.lessons.isEmpty ? null : c.lessons.first;
  }

  void _onSession() {
    final id = session.user?.id;
    if (id != _lastUser) {
      _lastUser = id;
      refresh();
    } else {
      notifyListeners(); // üyelik seviyesi değişmiş olabilir
    }
  }

  // ── Okuma ──────────────────────────────────────────────────────────────

  Future<void> refresh() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      if (isDemo) {
        if (_courses.isEmpty) _courses = [...demoCourses];
      } else {
        final rows = await _db
            .from('courses')
            .select('*, lessons(*)')
            .order('sort_order')
            .order('created_at');
        _courses = rows.map(Course.fromJson).toList();

        final hero = await _db
            .from('site_settings')
            .select('value')
            .eq('key', 'hero_video_url')
            .maybeSingle();
        _heroVideoUrl = hero?['value'] as String?;

        final uid = session.user?.id;
        if (uid != null) {
          final enr = await _db
              .from('enrollments')
              .select('course_id')
              .eq('user_id', uid);
          _enrolled = enr.map((r) => r['course_id'] as String).toSet();
          final prog = await _db
              .from('lesson_progress')
              .select('lesson_id')
              .eq('user_id', uid);
          _completed = prog.map((r) => r['lesson_id'] as String).toSet();
        } else {
          _enrolled = {};
          _completed = {};
        }
      }
    } catch (e) {
      _error = 'Eğitimler yüklenemedi. Lütfen sayfayı yenile.';
      debugPrint('LMS refresh: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Ders dosyasının geçici (1 saatlik) bağlantısı. Erişim sunucuda
  /// Storage RLS politikasıyla doğrulanır; yetkisiz istekte hata döner.
  Future<Uri> fileUrl(Lesson l) async {
    if (isDemo || l.storagePath == 'demo') {
      return Uri.parse(
        l.kind == LessonKind.video ? demoVideoUrl : 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
      );
    }
    if (!l.hasFile) throw AuthFailure('Bu dersin dosyası henüz yüklenmedi.');
    try {
      final url = await _db.storage
          .from('course-media')
          .createSignedUrl(l.storagePath!, 3600);
      return Uri.parse(url);
    } on sb.StorageException {
      throw AuthFailure(
        'Bu derse erişimin yok. Eğitimi satın alarak açabilirsin.',
      );
    }
  }

  Future<void> markCompleted(Lesson l) async {
    if (_completed.contains(l.id) || !session.signedIn) return;
    _completed = {..._completed, l.id};
    notifyListeners();
    if (!isDemo) {
      await _db.from('lesson_progress').upsert({
        'user_id': session.user!.id,
        'lesson_id': l.id,
      });
    }
  }

  // ── Satın alma ─────────────────────────────────────────────────────────

  /// Stripe Checkout (tek seferlik ödeme) bağlantısı. Demo modda anında açar ve null döner.
  Future<Uri?> checkout(Course c) async {
    if (!session.signedIn) throw AuthFailure('Önce giriş yapmalısın.');
    if (isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      _enrolled = {..._enrolled, c.id};
      notifyListeners();
      return null;
    }
    try {
      final res = await _db.functions.invoke(
        'create-course-checkout',
        body: {
          'course_id': c.id,
          'success_url': '${AppConfig.siteUrl}/egitim/${c.slug}?durum=basarili',
          'cancel_url': '${AppConfig.siteUrl}/egitim/${c.slug}?durum=iptal',
        },
      );
      return Uri.parse((res.data as Map)['url'] as String);
    } on sb.FunctionException catch (e) {
      throw AuthFailure('Ödeme servisine ulaşılamadı (${e.status}).');
    }
  }

  /// Ödeme dönüşünde webhook'un kaydı oluşturmasını bekler.
  Future<bool> waitForEnrollment(Course c) async {
    for (var i = 0; i < 6; i++) {
      await refresh();
      if (_enrolled.contains(c.id)) return true;
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    return false;
  }

  // ── Yönetim (yalnızca is_admin) ─────────────────────────────────────────

  static String newId() {
    final r = Random.secure();
    final b = List<int>.generate(16, (_) => r.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
        '${h.substring(16, 20)}-${h.substring(20)}';
  }

  void _replaceLocal(Course c) {
    final i = _courses.indexWhere((x) => x.id == c.id);
    if (i >= 0) {
      _courses[i] = c;
    } else {
      _courses = [..._courses, c];
    }
    notifyListeners();
  }

  Future<void> saveCourse(Course c) async {
    if (!isDemo) await _db.from('courses').upsert(c.toRow());
    _replaceLocal(c.copyWith(lessons: byId(c.id)?.lessons ?? c.lessons));
  }

  Future<void> deleteCourse(Course c) async {
    if (!isDemo) await _db.from('courses').delete().eq('id', c.id);
    _courses = _courses.where((x) => x.id != c.id).toList();
    notifyListeners();
  }

  Future<void> saveLesson(Lesson l) async {
    if (!isDemo) await _db.from('lessons').upsert(l.toJson());
    final c = byId(l.courseId);
    if (c == null) return;
    final lessons = [...c.lessons.where((x) => x.id != l.id), l]
      ..sort((a, b) => a.position.compareTo(b.position));
    _replaceLocal(c.copyWith(lessons: lessons));
  }

  Future<void> deleteLesson(Lesson l) async {
    if (!isDemo) {
      if (l.hasFile) {
        await _db.storage.from('course-media').remove([l.storagePath!]);
      }
      await _db.from('lessons').delete().eq('id', l.id);
    }
    final c = byId(l.courseId);
    if (c == null) return;
    _replaceLocal(
      c.copyWith(lessons: c.lessons.where((x) => x.id != l.id).toList()),
    );
  }

  /// Dersleri yeni sıraya göre numaralandırır.
  Future<void> reorder(Course c, List<Lesson> ordered) async {
    final renumbered = [
      for (var i = 0; i < ordered.length; i++)
        ordered[i].copyWith(position: i + 1),
    ];
    if (!isDemo) {
      await _db.from('lessons').upsert([
        for (final l in renumbered) l.toJson(),
      ]);
    }
    _replaceLocal(c.copyWith(lessons: renumbered));
  }

  /// Video/PDF yükler ve dersin `storage_path` alanını günceller.
  Future<Lesson> uploadLessonFile(
    Lesson l, {
    required String fileName,
    required Uint8List bytes,
  }) async {
    if (isDemo) {
      throw AuthFailure(
        'Demo modda dosya yüklenmez. Supabase bağlandığında çalışır.',
      );
    }
    final ext = fileName.contains('.')
        ? fileName.split('.').last.toLowerCase()
        : 'bin';
    final path =
        '${l.courseId}/${l.id}/${DateTime.now().millisecondsSinceEpoch}.$ext';
    final type = switch (ext) {
      'mp4' => 'video/mp4',
      'mov' => 'video/quicktime',
      'webm' => 'video/webm',
      'm4v' => 'video/x-m4v',
      'pdf' => 'application/pdf',
      _ => 'application/octet-stream',
    };
    await _db.storage
        .from('course-media')
        .uploadBinary(
          path,
          bytes,
          fileOptions: sb.FileOptions(contentType: type, upsert: true),
        );
    if (l.hasFile && l.storagePath != 'demo') {
      await _db.storage.from('course-media').remove([l.storagePath!]);
    }
    final updated = l.copyWith(storagePath: path);
    await saveLesson(updated);
    return updated;
  }

  /// Kapak görseli (herkese açık `course-covers` bucket'ı).
  Future<String> uploadCover(
    Course c, {
    required String fileName,
    required Uint8List bytes,
  }) async {
    if (isDemo) {
      throw AuthFailure(
        'Demo modda dosya yüklenmez. Supabase bağlandığında çalışır.',
      );
    }
    final ext = fileName.split('.').last.toLowerCase();
    final path = '${c.id}/${DateTime.now().millisecondsSinceEpoch}.$ext';
    await _db.storage
        .from('course-covers')
        .uploadBinary(
          path,
          bytes,
          fileOptions: sb.FileOptions(
            contentType: ext == 'png' ? 'image/png' : 'image/jpeg',
            upsert: true,
          ),
        );
    return _db.storage.from('course-covers').getPublicUrl(path);
  }

  // ── Ücretsiz rehberler (ad, soyad, e-posta karşılığı) ───────────────────

  final List<Lead> _demoLeads = [];

  /// Talebi kaydeder ve PDF'in geçici (24 saatlik) bağlantısını döner.
  /// Demo modda talep yalnızca bu oturumda tutulur ve null döner.
  Future<Uri?> requestGuide({
    required String slug,
    required String firstName,
    required String lastName,
    required String email,
    required bool marketingConsent,
    String honeypot = '',
  }) async {
    if (isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      _demoLeads.insert(
        0,
        Lead(
          firstName: firstName,
          lastName: lastName,
          email: email,
          guideSlug: slug,
          createdAt: DateTime.now(),
          marketingConsent: marketingConsent,
        ),
      );
      notifyListeners();
      return null;
    }
    try {
      final res = await _db.functions.invoke(
        'request-guide',
        body: {
          'slug': slug,
          'first_name': firstName,
          'last_name': lastName,
          'email': email,
          'kvkk_consent': true,
          'marketing_consent': marketingConsent,
          'website': honeypot,
        },
      );
      return Uri.parse((res.data as Map)['url'] as String);
    } on sb.FunctionException catch (e) {
      throw AuthFailure(guideErrorMessage(e.status, e.details));
    } catch (e) {
      throw AuthFailure(
        'Şu an gönderemedik. Lütfen birazdan tekrar dene. (Ayrıntı: $e)',
      );
    }
  }

  /// Yönetim paneli: rehber talepleri (en yeni önce).
  Future<List<Lead>> listLeads() async {
    if (isDemo) return List.unmodifiable(_demoLeads);
    final rows = await _db
        .from('leads')
        .select(
          'first_name, last_name, email, guide_slug, created_at, marketing_consent, request_count',
        )
        .order('created_at', ascending: false)
        .limit(5000);
    return rows.map(Lead.fromJson).toList();
  }

  /// Rehber PDF'i yüklü mü? (yönetim paneli)
  Future<bool> guideHasFile(String slug) async {
    if (isDemo) return false;
    final row = await _db
        .from('guides')
        .select('storage_path')
        .eq('slug', slug)
        .maybeSingle();
    final p = row?['storage_path'] as String?;
    return p != null && p.isNotEmpty;
  }

  /// Rehber PDF'ini özel `guides` bucket'ına yükler.
  Future<void> uploadGuidePdf(
    String slug, {
    required Uint8List bytes,
    required String title,
  }) async {
    if (isDemo) {
      throw AuthFailure(
        'Demo modda dosya yüklenmez. Supabase bağlandığında çalışır.',
      );
    }
    final path = '$slug/${DateTime.now().millisecondsSinceEpoch}.pdf';
    await _db.storage
        .from('guides')
        .uploadBinary(
          path,
          bytes,
          fileOptions: const sb.FileOptions(
            contentType: 'application/pdf',
            upsert: true,
          ),
        );
    await _db.from('guides').upsert({
      'slug': slug,
      'title': title,
      'storage_path': path,
      'active': true,
    });
  }

  /// Ana sayfa videosunu herkese açık `site` bucket'ına yükler.
  Future<void> uploadHeroVideo({
    required String fileName,
    required Uint8List bytes,
  }) async {
    if (isDemo) {
      throw AuthFailure(
        'Demo modda dosya yüklenmez. Supabase bağlandığında çalışır.',
      );
    }
    final ext = fileName.split('.').last.toLowerCase();
    final path = 'hero/${DateTime.now().millisecondsSinceEpoch}.$ext';
    await _db.storage
        .from('site')
        .uploadBinary(
          path,
          bytes,
          fileOptions: sb.FileOptions(
            contentType: ext == 'webm' ? 'video/webm' : 'video/mp4',
            upsert: true,
            cacheControl: '31536000',
          ),
        );
    final url = _db.storage.from('site').getPublicUrl(path);
    await _db.from('site_settings').upsert({
      'key': 'hero_video_url',
      'value': url,
    });
    _heroVideoUrl = url;
    notifyListeners();
  }

  Future<void> clearHeroVideo() async {
    if (!isDemo) {
      await _db.from('site_settings').delete().eq('key', 'hero_video_url');
    }
    _heroVideoUrl = null;
    notifyListeners();
  }

  @override
  void dispose() {
    session.removeListener(_onSession);
    super.dispose();
  }
}

class LmsScope extends InheritedNotifier<Lms> {
  const LmsScope({super.key, required Lms lms, required super.child})
    : super(notifier: lms);

  static Lms of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LmsScope>()!.notifier!;

  static Lms read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LmsScope>()!.notifier!;
}

extension LmsContext on BuildContext {
  Lms get lms => LmsScope.of(this);
  Lms get lmsRead => LmsScope.read(this);
}

/// Fiyatı Türkçe biçimde yazar: 1290 → "₺1.290".
String formatTry(int v) {
  final s = v.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '₺$b';
}

/// Üyelik adı kısaltması (rozetlerde).
String tierShort(Tier t) => t == Tier.icon ? 'PREMIUM' : t.name;

/// Rehber fonksiyonu hatasını kullanıcıya (ve kurulum yapan yöneticiye)
/// anlaşılır bir metne çevirir. Sondaki kısa kod, sorunu bulmayı kolaylaştırır.
String guideErrorMessage(int status, Object? details) {
  final map = details is Map ? details : null;
  final code = map?['error'] as String?;
  final detail = map?['detail'] as String?;
  final known = switch (code) {
    'invalid_email' => 'Geçerli bir e-posta adresi gir.',
    'missing_name' => 'Adını ve soyadını yaz.',
    'consent_required' => 'Devam etmek için aydınlatma metnini onaylamalısın.',
    'guide_not_ready' => 'Rehber çok yakında burada. Biraz sonra tekrar dene.',
    'too_many_requests' =>
      'Çok fazla deneme yapıldı. Birkaç dakika sonra tekrar dene.',
    _ => null,
  };
  if (known != null) return known;
  final hint = switch ((status, code)) {
    (404, null) => 'request-guide fonksiyonu bulunamadı',
    (401, _) || (403, _) => 'fonksiyonda "Verify JWT" açık',
    (_, 'guide_not_found') => 'guides tablosunda rehber kaydı yok',
    (_, 'db_error') => 'veritabanı: ${detail ?? '-'}',
    (_, 'save_failed') => 'talep kaydedilemedi: ${detail ?? '-'}',
    (_, 'link_failed') => 'PDF bağlantısı üretilemedi: ${detail ?? '-'}',
    _ => 'kod ${code ?? status}',
  };
  return 'Şu an gönderemedik. Lütfen birazdan tekrar dene. ($hint)';
}
