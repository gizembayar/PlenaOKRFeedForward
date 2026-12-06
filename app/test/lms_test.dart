import 'package:flutter_test/flutter_test.dart';
import 'package:notdulbutcool/data/guides.dart';
import 'package:notdulbutcool/data/lms.dart';
import 'package:notdulbutcool/data/models.dart';
import 'package:notdulbutcool/services/lms.dart';

void main() {
  test('slugify Türkçe karakterleri sadeleştirir', () {
    expect(slugify('Hayatımın Yeni Sezonu!'), 'hayatimin-yeni-sezonu');
    expect(slugify('  Çiçek & Şükran  Öğreniyor '), 'cicek-sukran-ogreniyor');
  });

  test('formatTry binlik ayırıcı kullanır', () {
    expect(formatTry(790), '₺790');
    expect(formatTry(1290), '₺1.290');
    expect(formatTry(12900), '₺12.900');
  });

  test('Course.fromJson dersleri sıralar ve üyelik kapsamını okur', () {
    final c = Course.fromJson({
      'id': 'c1',
      'slug': 'deneme',
      'title': 'Deneme',
      'area': 'future',
      'price_try': 590,
      'included_in_tier': 'icon',
      'published': true,
      'outcomes': ['a', 'b'],
      'lessons': [
        {
          'id': 'l2',
          'course_id': 'c1',
          'position': 2,
          'title': 'İki',
          'kind': 'pdf',
        },
        {
          'id': 'l1',
          'course_id': 'c1',
          'position': 1,
          'title': 'Bir',
          'kind': 'video',
          'duration_minutes': 9,
        },
      ],
    });
    expect(c.lessons.map((l) => l.id), ['l1', 'l2']);
    expect(c.lessons.last.kind, LessonKind.pdf);
    expect(c.includedInTier, Tier.icon);
    expect(c.area, CoolArea.future);
    expect(c.summary, '2 ders • 9 dk • 1 PDF');
    expect(c.toRow()['included_in_tier'], 'icon');
  });

  test('Lms.newId geçerli UUID v4 üretir', () {
    final id = Lms.newId();
    expect(
      RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      ).hasMatch(id),
      isTrue,
    );
  });

  test('e-posta doğrulama', () {
    expect(isValidEmail('ayse@example.com'), isTrue);
    expect(isValidEmail(' ayse.k@alan.com.tr '), isTrue);
    expect(isValidEmail('ayse@'), isFalse);
    expect(isValidEmail('ayse example.com'), isFalse);
  });

  test('CSV Excel için BOM, noktalı virgül ve kaçış kullanır', () {
    final csv = leadsToCsv([
      Lead(
        firstName: 'Ayşe "Ay"',
        lastName: 'Kaya',
        email: 'ayse@example.com',
        guideSlug: 'kendime-bir-hayat-borcluyum',
        createdAt: DateTime(2026, 12, 4, 9, 5),
        marketingConsent: true,
      ),
    ]);
    expect(csv.startsWith('﻿"Ad";"Soyad";"E-posta"'), isTrue);
    expect(csv, contains('"Ayşe ""Ay""";"Kaya";"ayse@example.com"'));
    expect(csv, contains('"04.12.2026 09:05";"Evet";"1"'));
  });

  test('rehber hata mesajları sebebi gösterir', () {
    expect(
      guideErrorMessage(400, {'error': 'invalid_email'}),
      contains('Geçerli bir e-posta'),
    );
    expect(
      guideErrorMessage(404, null),
      contains('request-guide fonksiyonu bulunamadı'),
    );
    expect(guideErrorMessage(401, null), contains('Verify JWT'));
    expect(
      guideErrorMessage(503, {'error': 'guide_not_ready'}),
      contains('çok yakında'),
    );
    expect(
      guideErrorMessage(500, {
        'error': 'db_error',
        'detail': 'permission denied for table guides',
      }),
      contains('permission denied for table guides'),
    );
  });
}
