# NDBC Eğitim Planı → eğitim verisi (tek kaynak)
def day(fark, ornek, uyg, adim):
    return (f"Farkındalık: {fark}\n\nGündelik hayattan: {ornek}\n\n"
            f"Uygulama: {uyg}\n\nKüçük adım: {adim}")

COURSES = [
 dict(
  slug='icimizde-kalanlar', title='İçimizde Kalanlar',
  subtitle='Ücretsiz 5 günlük eğitim · günde 10–15 dakika',
  description=('Bitti dediğimiz bir hikâyenin içimizde kalan parçalarıyla tanışmak için beş gün. '
    'Her gün 10–15 dakikalık samimi ve bilimsel temelli bir video: bir güçlü farkındalık, '
    'gündelik hayattan örnekler, kısa bir uygulama ve hayata taşınacak küçük bir adım. '
    'Kitapçık, çıktı ya da ödev yükü yok. Beşinci gün seni YENİ SEZON’un kapısına getirir.'),
  area='mind', price=0, tier=None, published=True, sort=1,
  instructor='Derya Billur Erez',
  outcomes=['İçinde kalan duyguları adlandırmak ve çelişkili duygulara alan açmak',
            'Kafandaki bitmeyen konuşmaları fark edip yavaşlatmak',
            'Kendine acımadan, kendine şefkatle bakabilmek',
            'Bu dönemde kim olduğunu ve neye ihtiyacın olduğunu yeniden sormak'],
  lessons=[
   ('1. Gün · İçimde ne kaldı?',
    day('Bazen özlediğimiz kişi değil, onunla hayal ettiğimiz hayattır. İkisini ayırmak, yasın yükünü hafifletir.',
        'Bir şarkı, bir restoran ya da bir pazar sabahı… Birden gelen o sızının neye ait olduğunu birlikte konuşuyoruz.',
        'İki sütun: “Onu özlüyorum” ve “O hayali özlüyorum”. Aklına gelenleri ilgili sütuna yaz. Yargılama, sadece ayır.',
        'Bugün sana sızı veren bir şeye “Bu, hayalime ait” diyebildiğin bir an yakala.'), True),
   ('2. Gün · Kafamın içinde bitmeyen konuşmalar',
    day('“Keşke”ler ve zihinde yapılan hesaplaşmalar çözüm üretmeden döner durur. Buna ruminasyon diyoruz; fark edildiğinde yavaşlar.',
        'Duşta, trafikte ya da yatmadan önce kafanda süren o tartışma… Tanıdık geldi mi?',
        'Kafandaki konuşmayı fark ettiğinde ona bir isim ver: “Yine mahkeme salonu.” Sonra nefesini üç kez uzat.',
        'Bugün bir “keşke”yi “Bundan sonra…” ile başlayan bir cümleye çevir.'), False),
   ('3. Gün · Kendini de boşama',
    day('Ayrılıktan sonra en sert eleştirmenimiz çoğu zaman kendimiz oluruz. Öz şefkat, kendine acımak değil; kendine bir dost gibi davranmaktır.',
        '“Nasıl görmedim?”, “Neden bu kadar dayandım?” cümleleri. Aynısını en yakın arkadaşına söyler miydin?',
        'İç sesinin bugünkü en sert cümlesini yaz. Altına, aynı durumdaki bir arkadaşına söyleyeceğin cümleyi yaz.',
        'Bugün kendine bir kez, bir arkadaşına konuşur gibi konuş.'), False),
   ('4. Gün · Herkesi tanıyorum, kendimi değil',
    day('Uzun ilişkilerde tercihlerimiz birbirine karışır. “Ben kimim?” sorusunun bulanıklaşması bir eksiklik değil, yeniden tanışma fırsatıdır.',
        'Herkesin kahvesini, en sevdiği yemeği biliyorsun. Peki seninki gerçekten hangisi?',
        'Üç küçük tercihini düşün: müzik, renk, bir hafta sonu. Her biri için sor: “Bu benim mi, alışkanlık mı?”',
        'Bugün yalnızca senin seçtiğin küçük bir şey yap: bir şarkı, bir yol, bir tatlı.'), False),
   ('5. Gün · Hayatımda bana da yer var mı?',
    day('Özerklik; kendi kararlarını verme ve kendi ihtiyaçlarına yer açma hâli. Yeni ihtimaller tam da burada başlar.',
        'Takvimine herkesi yazıyorsun: işi, çocukları, aileyi. Kendini en son ne zaman yazdın?',
        'Önümüzdeki 7 gün için takvimine sadece senin olan 30 dakika ekle ve ona bir isim ver.',
        'Kendine ait bu randevuya sadık kal. Hazır olduğunda YENİ SEZON seni bekliyor.'), False),
  ]),
 dict(
  slug='yeni-sezon', title='Yeni Sezon',
  subtitle='30 günde duygusal yükten hayata dönüşe',
  description=('Dört sütun, otuz gün. Önce taşıdığın duygusal yükü hafifletiyoruz; sonra kim olduğunu, '
    'neyi istediğini yeniden keşfediyoruz; ardından karar vermek, sınır koymak ve kendine izin vermek '
    'üzerine çalışıyoruz; en sonunda da sosyal bağlarla, yeni deneyimlerle ve keyifle hayatına dönüyoruz. '
    'Her gün kısa bir video ve hayata taşınacak küçük bir adım.'),
  area='me', price=1990, tier='cool', published=True, sort=2,
  instructor='Derya Billur Erez',
  outcomes=['Duygularını düzenlemek ve düşünce alışkanlıklarını fark etmek',
            'Değerlerini, arzularını ve ihtiyaçlarını netleştirmek',
            'Kişisel sınırlar koymak ve kendi kararlarını vermek',
            'Yeni deneyimlerle ve sosyal bağlarla geleceğini tasarlamak'],
  lessons=[
   # Sütun 1: Duygusal yük (1–8)
   ('1. Gün · Sezon açılışı: Neredeyim?', 'Duygusal yük · Bugünkü hâlini yargılamadan fark etmek ve 30 günün haritasını çıkarmak.', True),
   ('2. Gün · Duyguların dili', 'Duygusal yük · Duyguyu bastırmak ile ona kapılmak arasında üçüncü bir yol: adlandırmak.', False),
   ('3. Gün · Dalga geldiğinde', 'Duygusal yük · Yoğun duygu anlarında beden ve nefesle yapılan kısa düzenleme pratikleri.', False),
   ('4. Gün · Düşünce alışkanlıkları', 'Duygusal yük · Kendiliğinden gelen olumsuz düşünceleri fark etmek ve onlarla tartışmayı öğrenmek.', False),
   ('5. Gün · Felaket senaryoları', 'Duygusal yük · “Ya hep böyle kalırsa?” düşüncesini daha gerçekçi bir cümleye dönüştürmek.', False),
   ('6. Gün · İçimdeki eleştirmen', 'Duygusal yük · Öz eleştirinin sesini tanımak ve yerine destekleyici bir iç ses koymak.', False),
   ('7. Gün · Geçmişin bugüne uzanan elleri', 'Duygusal yük · Geçmişte öğrendiklerimizin bugünkü tepkilerimizi nasıl yönlendirdiğini görmek.', False),
   ('8. Gün · Bırakılacaklar listesi', 'Duygusal yük · Artık taşımak istemediğin bir inancı, alışkanlığı ya da rolü bilinçli olarak bırakmak.', False),
   # Sütun 2: Yeniden keşif (9–15)
   ('9. Gün · Ben kimim, şimdi?', 'Yeniden keşif · Rollerin (anne, eş, çalışan) altında kalan kimliğinle yeniden tanışmak.', False),
   ('10. Gün · Değerlerimin pusulası', 'Yeniden keşif · Hayatında gerçekten önemli olan beş değeri seçmek ve sıralamak.', False),
   ('11. Gün · Arzular ve “olmalı”lar', 'Yeniden keşif · İstediklerini, başkalarının senden beklediklerinden ayırmak.', False),
   ('12. Gün · İhtiyaçlarım', 'Yeniden keşif · Duygusal, sosyal ve bedensel ihtiyaçlarını tanımak; onları dile getirmeye başlamak.', False),
   ('13. Gün · Küçük tercihler, büyük işaretler', 'Yeniden keşif · Gündelik tercihlerin üzerinden “bana ne iyi geliyor?” sorusuna cevap aramak.', False),
   ('14. Gün · Ertelenmiş hayallerim', 'Yeniden keşif · Yıllardır rafta bekleyen hayalleri gün ışığına çıkarmak.', False),
   ('15. Gün · Yeni ben portresi', 'Yeniden keşif · İlk yarının özetini çıkarmak ve kendine dair yeni bir tanım yazmak.', False),
   # Sütun 3: Özerklik ve eylem (16–23)
   ('16. Gün · Karar vermek bir kas', 'Özerklik ve eylem · Küçük kararlarla başlayarak kendi kararlarına güvenmeyi yeniden öğrenmek.', False),
   ('17. Gün · Sınır nedir, ne değildir?', 'Özerklik ve eylem · Sınırların duvar değil, ilişkileri koruyan çerçeveler olduğunu anlamak.', False),
   ('18. Gün · Hayır diyebilmek', 'Özerklik ve eylem · Suçluluk duymadan, net ve nazik bir “hayır” cümlesi kurmak.', False),
   ('19. Gün · Eski ilişkiyle yeni sınırlar', 'Özerklik ve eylem · Eski eşle ve ortak çevreyle iletişimde sağlıklı sınırlar belirlemek.', False),
   ('20. Gün · Kendime izin veriyorum', 'Özerklik ve eylem · Keyif almaya, dinlenmeye ve kendin için harcamaya izin vermek.', False),
   ('21. Gün · Alışkanlık değişiminin anatomisi', 'Özerklik ve eylem · Davranış değişikliğinin küçük ve tekrarlanan adımlarla nasıl kalıcı hâle geldiğini görmek.', False),
   ('22. Gün · Engel çıktığında', 'Özerklik ve eylem · Aksilikleri başarısızlık değil, rotayı düzeltme fırsatı olarak ele almak.', False),
   ('23. Gün · Benim kurallarım', 'Özerklik ve eylem · Kendi hayatın için kısa ve sana ait bir yol haritası oluşturmak.', False),
   # Sütun 4: Hayata dönüş (24–30)
   ('24. Gün · Özgürlüğün tadı', 'Hayata dönüş · Yeni özgürlüğünü bir yük değil, bir alan olarak görmeye başlamak.', False),
   ('25. Gün · Yalnız değil, bağımsız', 'Hayata dönüş · Yalnızlık duygusu ile yalnız kalabilme becerisi arasındaki farkı keşfetmek.', False),
   ('26. Gün · Yeni çevrem', 'Hayata dönüş · Sosyal bağlarını güçlendirmek ve yeni insanlarla tanışmanın küçük yollarını bulmak.', False),
   ('27. Gün · İlk defalar', 'Hayata dönüş · Hiç denemediğin bir deneyimi seçmek ve takvimine yazmak.', False),
   ('28. Gün · Keyif bir ihtiyaçtır', 'Hayata dönüş · Gündelik hayata keyif ve oyunu geri getirmek.', False),
   ('29. Gün · Geleceğimi tasarlıyorum', 'Hayata dönüş · Önümüzdeki bir yıl için gerçekçi ve ilham veren bir hayat tasarımı yapmak.', False),
   ('30. Gün · Sezon finali, yeni başlangıç', 'Hayata dönüş · 30 günü kutlamak, öğrendiklerini toplamak ve sıradaki adımı seçmek.', False),
  ]),
]

def pool(slug, title, subtitle, area, desc, lessons, sort):
    return dict(slug=slug, title=title, subtitle=subtitle, description=desc, area=area,
                price=490, tier='cool', published=False, sort=sort, instructor='Derya Billur Erez',
                outcomes=[], lessons=[(t, d, i == 0) for i, (t, d) in enumerate(lessons)])

COURSES += [
 pool('kendini-de-bosama', 'Kendini de Boşama', 'Öz şefkat', 'mind',
  'Ayrılığın ardından en sert eleştirmenimiz kendimiz olabiliyor. Bu eğitim, kendine acımadan ve kendini yargılamadan şefkatle yaklaşmayı öğretir.',
  [('Öz şefkat nedir, ne değildir?', 'Öz şefkati kendine acıma ve kendini kayırmaktan ayırmak.'),
   ('İç eleştirmeni tanımak', 'İç sesin cümlelerini fark etmek ve nereden geldiğini görmek.'),
   ('Kendine dost olmak', 'Zor anlarda kendine bir arkadaş gibi davranmanın pratikleri.'),
   ('Hatalarımla barışmak', 'Geçmişteki kararlara bugünün bilgisiyle değil, o günün koşullarıyla bakmak.')], 10),
 pool('ben-kimim-simdi', 'Ben Kimim, Şimdi?', 'Kimlik ve benlik', 'me',
  'Rollerin ve alışkanlıkların altında kalan kimliğinle yeniden tanışmak için bir yolculuk.',
  [('Rollerin altındaki ben', 'Anne, eş, çalışan… Rollerin dışında kim olduğunu sormak.'),
   ('Değerlerim', 'Hayatına yön veren değerleri seçmek ve sıralamak.'),
   ('Tercihlerim kime ait?', 'Gerçek tercihlerini alışkanlıklardan ayırmak.'),
   ('Yeni benliğimin taslağı', 'Kendine dair yeni ve sana ait bir tanım yazmak.')], 11),
 pool('kafamin-icindeki-kalabalik', 'Kafamın İçindeki Kalabalık', 'Düşünce alışkanlıkları', 'mind',
  'Bitmeyen iç konuşmaları, “keşke”leri ve felaket senaryolarını tanıyıp yavaşlatmayı öğreten bir eğitim.',
  [('Ruminasyon döngüsü', 'Aynı düşüncelerin neden dönüp durduğunu anlamak.'),
   ('Otomatik düşünceler', 'Kendiliğinden gelen düşünceleri yakalamak ve sorgulamak.'),
   ('Felaket senaryolarını yeniden yazmak', 'Kaygı veren düşünceleri daha gerçekçi cümlelere dönüştürmek.'),
   ('Zihne mola', 'Nefes ve dikkat pratikleriyle zihinsel gürültüyü azaltmak.')], 12),
 pool('icimin-sozlugu', 'İçimin Sözlüğü', 'Duygusal farkındalık', 'mind',
  'Duygularını tanımak, adlandırmak ve onlarla nasıl kalınacağını öğrenmek için bir eğitim.',
  [('Duyguların haritası', 'Temel duyguları ve bedendeki izlerini tanımak.'),
   ('Çelişkili duygular', 'Aynı anda özlem ve rahatlama hissetmenin normal olduğunu görmek.'),
   ('Duyguyu adlandırmak', 'Adı konan duygunun nasıl yumuşadığını deneyimlemek.'),
   ('Duyguyla kalmak', 'Bastırmadan ve kapılmadan duyguya alan açmak.')], 13),
 pool('kendimden-izinliyim', 'Kendimden İzinliyim', 'Özerklik ve kişisel sınırlar', 'me',
  'Karar vermek, sınır koymak ve kendine izin vermek üzerine uygulamalı bir eğitim.',
  [('Sınırların dili', 'Sınırların ilişkileri koruyan çerçeveler olduğunu anlamak.'),
   ('Net ve nazik bir hayır', 'Suçluluk duymadan hayır demenin yolları.'),
   ('Kendine izin vermek', 'Dinlenmeye, keyfe ve kendin için zamana izin vermek.'),
   ('Kendi kararlarım', 'Küçük kararlarla başlayarak kendine güveni yeniden inşa etmek.')], 14),
 pool('yalniz-degil-bagimsiz', 'Yalnız Değil, Bağımsız', 'Sosyal ilişkiler ve yalnızlık', 'social',
  'Yalnızlık duygusunu anlamak, yalnız kalabilmeyi öğrenmek ve yeni sosyal bağlar kurmak için bir eğitim.',
  [('Yalnızlık ve yalnız kalmak', 'İkisi arasındaki farkı keşfetmek.'),
   ('Kendimle vakit geçirmek', 'Tek başına keyifli zaman geçirmenin küçük ritüelleri.'),
   ('Çevremi yeniden kurmak', 'Var olan bağları güçlendirmek ve yeni insanlarla tanışmak.'),
   ('Yeni arkadaşlıklar', 'Yetişkinlikte arkadaş edinmenin cesaretli adımları.')], 15),
 pool('ozgurlugu-kullanma-kilavuzu', 'Özgürlüğü Kullanma Kılavuzu', 'Yaşam tasarımı ve yeni deneyimler', 'experience',
  'Yeni özgürlüğünü bir yük değil, bir alan olarak kullanmak; hayatını yeni deneyimlerle tasarlamak.',
  [('Özgürlük bir alan', 'Boşluk hissini bir olasılık alanına dönüştürmek.'),
   ('Ertelenmiş hayaller', 'Raftaki hayalleri gün ışığına çıkarmak.'),
   ('İlk defalar listesi', 'Hiç denemediğin deneyimleri seçip takvimine yazmak.'),
   ('Bir yıllık hayat tasarımı', 'Gerçekçi ve ilham veren bir yol haritası çizmek.')], 16),
]

# ── Ücretsiz rehberler: Spor ve Beslenme (Gizem Güneşdoğdu) ──────────────
SITE = 'https://notdulbutcool.com/media/'
HEALTH = ('Önemli: Spor geçmişi olmayanlar, bilinen bir rahatsızlığı, sakatlığı, ameliyat geçmişi ya da hamilelik '
          'gibi özel bir durumu olanlar başlamadan önce doktoruna danışmalıdır. Bu seri kişisel deneyime dayanır; '
          'tıbbi ya da profesyonel antrenörlük tavsiyesi yerine geçmez. Keskin ağrı, baş dönmesi, göğüs ağrısı ya da '
          'nefes darlığı hissedersen hemen dur.')
COURSES += [
 dict(
  slug='hareket', title='Hareket', cover='egitim/hareket-kapak.jpg',
  subtitle='Performans değil, keyif · 30–40 dakikalık ev antrenmanı',
  description=('Yoğun bir hayatın içinde, evde ya da dışarıda, kısa sürede tamamlanan ve gerçekten işe yarayan '
    'antrenmanlar. Bir mat, iki su şişesi ve kendine ayırdığın yarım saat. Gizem’in 23 yıllık spor deneyiminden '
    '(CrossFit, HYROX, koşu, fitness) süzülen, beş bölümlük tek akış: ısınma, alt vücut, üst vücut, core ve esneme. '
    'Vaktin azsa ısınma, tek bir bölüm ve esnemeyle 15–20 dakikada bitirebilirsin.\n\n' + HEALTH),
  area='sport', price=0, tier=None, published=True, sort=3,
  instructor='Gizem Güneşdoğdu',
  outcomes=['Haftada 3 gün, 30–40 dakikalık sürdürülebilir bir antrenman düzeni',
            'Kademeli yüklenmeyle (progressive overload) her hafta küçük bir adım',
            'Pahalı ekipman ya da spor salonu olmadan, evinin konforunda',
            'Gelişimini haftalık takip tablosuyla görmek'],
  lessons=[
   ('Hareket rehberi (PDF)',
    'Serinin yol haritası: bu seri kimden kime, kademeli yüklenmenin mantığı, beş bölümün yapısı, pratik ipuçları '
    've 8 haftalık gelişim takip tablosu. Yazdırıp buzdolabına asabilirsin.', True, 'pdf'),
   ('Başlamadan önce · Konfor alanından çıkıyoruz, evimizin konforunda',
    'Vücut aynı egzersizi hep aynı dirençle yaptığında ona alışır ve gelişim durur. Bu yüzden her hafta küçük ama '
    'düzenli bir adım atıyoruz: 1) ağırlıksız başla, 2) tekrarı artır, 3) seti artır, 4) ağırlığı artır, '
    '5) direnci artır, 6) tempoyu yavaşlat. Her basamak, bir öncekini rahat yapabildiğinde gelir.\n\n' + HEALTH, True),
   ('01 · Ön bilgi ve ısınma (5–7 dk)',
    'Eklemleri hazırlar, kalp atışını kademeli yükseltir, sakatlanma riskini azaltır. Hiçbir bölüme ısınmadan geçme.\n\n'
    'Örnek hareketler: boyun, omuz ve kalça çevirmeleri, yerinde yürüyüş, hafif squat.', False),
   ('02 · Alt vücut (8–10 dk)',
    'Vücudun en büyük kas grupları. Gün boyu oturmanın etkisini dengeler, metabolizmayı destekler.\n\n'
    'Örnek hareketler: squat, lunge, kalça köprüsü, calf raise.', False),
   ('03 · Üst vücut (8–10 dk)',
    'Göğüs, sırt, omuz ve kollar. Masa başı duruşunu düzeltmeye, omuzları açmaya yardımcı olur.\n\n'
    'Örnek hareketler: şınav, dambıl row, omuz press, biceps curl. Su şişesi ilk dambılın olabilir.', False),
   ('04 · Core (5–7 dk)',
    'Karın ve gövde dengesi. Belin ve sırtın en iyi koruyucusudur, tüm hareketlerin temelidir.\n\n'
    'Örnek hareketler: plank, dead bug, bisiklet crunch, yan plank. Nefesini tutma: zorlandığın anda nefes ver.', False),
   ('05 · Esneme (5 dk)',
    'Soğuma ve esneklik. Kasları gevşetir, ertesi günkü tutukluğu azaltır.\n\n'
    'Örnek hareketler: bacak arkası, kalça, göğüs ve omuz esnemeleri. Mükemmel antrenman yoktur, yapılan antrenman vardır.', False),
  ]),
 dict(
  slug='pencereyi-bul', title='Pencereyi Bul', cover='egitim/beslenme-kapak.jpg',
  subtitle='Beslenme rehberi · aralıklı oruç, 7 günlük menü, 17 tarif',
  description=('Yoğun bir hayatın, iş günlerinin, okul saatlerinin ve sosyal davetlerin arasında bedenini yormadan, '
    'yemeği hayatının merkezine koymadan nasıl beslenebilirsin? Gizem’in kendi yolculuğu, araştırmaların '
    'söyledikleri ve hemen deneyebileceğin sakin bir aralıklı oruç düzeni. Yasak liste yok.\n\n'
    'Önce şunu bil: Bu içerik bir diyetisyen ya da hekim programı değildir. Hamilelik/emzirme, diyabet, yeme '
    'bozukluğu geçmişi, kronik hastalık ya da aç karnına alınması gereken ilaçlar gibi durumlarda aralıklı oruca '
    'başlamadan önce hekimine danış.'),
  area='sport', price=0, tier=None, published=True, sort=4,
  instructor='Gizem Güneşdoğdu',
  outcomes=['Takvimine uyan yeme pencereni seçmek (12:12, 14:10 ya da 16:8)',
            'Kalori saymadan, avuç yöntemiyle porsiyon belirlemek',
            'Aç kalmadan, ölçülü bir kalori açığı ve yeterli proteinle beslenmek',
            '7 günlük örnek menü ve 35 dakikanın altında 17 pratik tarif'],
  lessons=[
   ('Pencereyi Bul · Beslenme rehberi (PDF, ~20 dk okuma)',
    'İçinde: Gizem’in hikâyesi, “aralıklı oruç herkes için değil” kontrol listesi, aralıklı oruç nedir ve bilim ne '
    'diyor, kendi pencereni bulma (12:12 · 14:10 · 16:8), pencereyi açarken ve kapatırken, sağlıklı kalori açığı, '
    'avuç yöntemi, zamanı olmayanlar için beş pratik, 7 günlük örnek menü ve 17 tarif.', True, 'pdf'),
  ]),
]
