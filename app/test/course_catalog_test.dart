import 'package:flutter_test/flutter_test.dart';
import 'package:notdulbutcool/data/course_catalog.dart';
import 'package:notdulbutcool/data/models.dart';

void main() {
  test('Eğitim planı: ücretsiz 5 gün, ücretli 30 gün, 7 taslak', () {
    final free = demoCourses.singleWhere((c) => c.slug == 'icimizde-kalanlar');
    expect(free.isFree, isTrue);
    expect(free.published, isTrue);
    expect(free.lessons.length, 5);

    final paid = demoCourses.singleWhere((c) => c.slug == 'yeni-sezon');
    expect(paid.priceTry, greaterThan(0));
    expect(paid.includedInTier, Tier.cool);
    expect(paid.lessons.length, 30);

    final drafts = demoCourses.where((c) => !c.published).toList();
    expect(drafts.length, 7);
  });

  test('kimlikler benzersiz, ders sıraları 1..n', () {
    final ids = <String>{};
    for (final c in demoCourses) {
      expect(ids.add(c.id), isTrue, reason: c.slug);
      for (final (i, l) in c.lessons.indexed) {
        expect(ids.add(l.id), isTrue, reason: l.title);
        expect(l.position, i + 1);
        expect(l.courseId, c.id);
        expect(l.description, isNotEmpty);
      }
    }
  });

  test('Spor ve beslenme rehberleri ücretsiz eğitim olarak var', () {
    final hareket = demoCourses.singleWhere((c) => c.slug == 'hareket');
    expect(hareket.isFree, isTrue);
    expect(hareket.area, CoolArea.sport);
    expect(hareket.lessons.first.kind.name, 'pdf');
    expect(hareket.videoCount, 6);

    final beslenme = demoCourses.singleWhere((c) => c.slug == 'pencereyi-bul');
    expect(beslenme.isFree, isTrue);
    expect(beslenme.videoCount, 0);
    expect(beslenme.pdfCount, 1);
  });
}
