-- NOT DUL, BUT COOL. — Eğitim planındaki eğitimler (NDBC Eğitim Planı)
-- 01 İçimizde Kalanlar (ücretsiz, 5 gün) · 02 Yeni Sezon (ücretli, 30 gün)
-- 03 Bağımsız eğitimler: TASLAK (published = false) — panelden yayına alınır.
-- Videolar yönetim panelinden yüklenir. Tekrar çalıştırmak güvenlidir:
-- mevcut kayıtlar (ve panelde yaptığın değişiklikler) korunur.

insert into public.courses (id, slug, title, subtitle, description, area, price_try, included_in_tier, instructor, outcomes, published, sort_order, cover_url) values (
  'f3b0f4cf-16e4-5bbf-adaf-0b4ceb111666', 'icimizde-kalanlar', 'İçimizde Kalanlar', 'Ücretsiz 5 günlük eğitim · günde 10–15 dakika',
  'Bitti dediğimiz bir hikâyenin içimizde kalan parçalarıyla tanışmak için beş gün. Her gün 10–15 dakikalık samimi ve bilimsel temelli bir video: bir güçlü farkındalık, gündelik hayattan örnekler, kısa bir uygulama ve hayata taşınacak küçük bir adım. Kitapçık, çıktı ya da ödev yükü yok. Beşinci gün seni YENİ SEZON’un kapısına getirir.',
  'mind', 0, null, 'Derya Billur Erez', array['İçinde kalan duyguları adlandırmak ve çelişkili duygulara alan açmak', 'Kafandaki bitmeyen konuşmaları fark edip yavaşlatmak', 'Kendine acımadan, kendine şefkatle bakabilmek', 'Bu dönemde kim olduğunu ve neye ihtiyacın olduğunu yeniden sormak']::text[], true, 1, null
) on conflict (slug) do nothing;

insert into public.lessons (id, course_id, position, title, kind, description, is_preview) values
  ('469eb541-e917-52ed-8898-112dce31231c', (select id from public.courses where slug = 'icimizde-kalanlar'), 1, '1. Gün · İçimde ne kaldı?', 'video', 'Farkındalık: Bazen özlediğimiz kişi değil, onunla hayal ettiğimiz hayattır. İkisini ayırmak, yasın yükünü hafifletir.

Gündelik hayattan: Bir şarkı, bir restoran ya da bir pazar sabahı… Birden gelen o sızının neye ait olduğunu birlikte konuşuyoruz.

Uygulama: İki sütun: “Onu özlüyorum” ve “O hayali özlüyorum”. Aklına gelenleri ilgili sütuna yaz. Yargılama, sadece ayır.

Küçük adım: Bugün sana sızı veren bir şeye “Bu, hayalime ait” diyebildiğin bir an yakala.', true),
  ('4b625ce5-70ef-5464-abbc-d7dcd8e8a1b3', (select id from public.courses where slug = 'icimizde-kalanlar'), 2, '2. Gün · Kafamın içinde bitmeyen konuşmalar', 'video', 'Farkındalık: “Keşke”ler ve zihinde yapılan hesaplaşmalar çözüm üretmeden döner durur. Buna ruminasyon diyoruz; fark edildiğinde yavaşlar.

Gündelik hayattan: Duşta, trafikte ya da yatmadan önce kafanda süren o tartışma… Tanıdık geldi mi?

Uygulama: Kafandaki konuşmayı fark ettiğinde ona bir isim ver: “Yine mahkeme salonu.” Sonra nefesini üç kez uzat.

Küçük adım: Bugün bir “keşke”yi “Bundan sonra…” ile başlayan bir cümleye çevir.', false),
  ('94e2adc5-6757-565d-a324-615aa98a679e', (select id from public.courses where slug = 'icimizde-kalanlar'), 3, '3. Gün · Kendini de boşama', 'video', 'Farkındalık: Ayrılıktan sonra en sert eleştirmenimiz çoğu zaman kendimiz oluruz. Öz şefkat, kendine acımak değil; kendine bir dost gibi davranmaktır.

Gündelik hayattan: “Nasıl görmedim?”, “Neden bu kadar dayandım?” cümleleri. Aynısını en yakın arkadaşına söyler miydin?

Uygulama: İç sesinin bugünkü en sert cümlesini yaz. Altına, aynı durumdaki bir arkadaşına söyleyeceğin cümleyi yaz.

Küçük adım: Bugün kendine bir kez, bir arkadaşına konuşur gibi konuş.', false),
  ('a207306e-bd34-5a04-9cad-6da1d095d818', (select id from public.courses where slug = 'icimizde-kalanlar'), 4, '4. Gün · Herkesi tanıyorum, kendimi değil', 'video', 'Farkındalık: Uzun ilişkilerde tercihlerimiz birbirine karışır. “Ben kimim?” sorusunun bulanıklaşması bir eksiklik değil, yeniden tanışma fırsatıdır.

Gündelik hayattan: Herkesin kahvesini, en sevdiği yemeği biliyorsun. Peki seninki gerçekten hangisi?

Uygulama: Üç küçük tercihini düşün: müzik, renk, bir hafta sonu. Her biri için sor: “Bu benim mi, alışkanlık mı?”

Küçük adım: Bugün yalnızca senin seçtiğin küçük bir şey yap: bir şarkı, bir yol, bir tatlı.', false),
  ('03328b4a-b491-5d1c-a06d-3bf2775ddd6f', (select id from public.courses where slug = 'icimizde-kalanlar'), 5, '5. Gün · Hayatımda bana da yer var mı?', 'video', 'Farkındalık: Özerklik; kendi kararlarını verme ve kendi ihtiyaçlarına yer açma hâli. Yeni ihtimaller tam da burada başlar.

Gündelik hayattan: Takvimine herkesi yazıyorsun: işi, çocukları, aileyi. Kendini en son ne zaman yazdın?

Uygulama: Önümüzdeki 7 gün için takvimine sadece senin olan 30 dakika ekle ve ona bir isim ver.

Küçük adım: Kendine ait bu randevuya sadık kal. Hazır olduğunda YENİ SEZON seni bekliyor.', false)
on conflict (id) do nothing;

insert into public.courses (id, slug, title, subtitle, description, area, price_try, included_in_tier, instructor, outcomes, published, sort_order, cover_url) values (
  'a6df5e7d-9a4a-5e44-9a8b-1187c847298c', 'yeni-sezon', 'Yeni Sezon', '30 günde duygusal yükten hayata dönüşe',
  'Dört sütun, otuz gün. Önce taşıdığın duygusal yükü hafifletiyoruz; sonra kim olduğunu, neyi istediğini yeniden keşfediyoruz; ardından karar vermek, sınır koymak ve kendine izin vermek üzerine çalışıyoruz; en sonunda da sosyal bağlarla, yeni deneyimlerle ve keyifle hayatına dönüyoruz. Her gün kısa bir video ve hayata taşınacak küçük bir adım.',
  'me', 1990, 'cool', 'Derya Billur Erez', array['Duygularını düzenlemek ve düşünce alışkanlıklarını fark etmek', 'Değerlerini, arzularını ve ihtiyaçlarını netleştirmek', 'Kişisel sınırlar koymak ve kendi kararlarını vermek', 'Yeni deneyimlerle ve sosyal bağlarla geleceğini tasarlamak']::text[], true, 2, null
) on conflict (slug) do nothing;

insert into public.lessons (id, course_id, position, title, kind, description, is_preview) values
  ('47bc3ba6-a36f-52cd-be51-a3c3d97df6e5', (select id from public.courses where slug = 'yeni-sezon'), 1, '1. Gün · Sezon açılışı: Neredeyim?', 'video', 'Duygusal yük · Bugünkü hâlini yargılamadan fark etmek ve 30 günün haritasını çıkarmak.', true),
  ('227d55e4-e088-5167-bf24-8b3ef2177f04', (select id from public.courses where slug = 'yeni-sezon'), 2, '2. Gün · Duyguların dili', 'video', 'Duygusal yük · Duyguyu bastırmak ile ona kapılmak arasında üçüncü bir yol: adlandırmak.', false),
  ('97f8cac4-5279-54e9-82d5-8df1810429f8', (select id from public.courses where slug = 'yeni-sezon'), 3, '3. Gün · Dalga geldiğinde', 'video', 'Duygusal yük · Yoğun duygu anlarında beden ve nefesle yapılan kısa düzenleme pratikleri.', false),
  ('0a858745-3fad-5b83-87e5-813a2ebf3c95', (select id from public.courses where slug = 'yeni-sezon'), 4, '4. Gün · Düşünce alışkanlıkları', 'video', 'Duygusal yük · Kendiliğinden gelen olumsuz düşünceleri fark etmek ve onlarla tartışmayı öğrenmek.', false),
  ('a8751a1b-5e59-58d7-b7ac-c0301d285b01', (select id from public.courses where slug = 'yeni-sezon'), 5, '5. Gün · Felaket senaryoları', 'video', 'Duygusal yük · “Ya hep böyle kalırsa?” düşüncesini daha gerçekçi bir cümleye dönüştürmek.', false),
  ('bfa86de5-7764-542e-86bf-686178873f54', (select id from public.courses where slug = 'yeni-sezon'), 6, '6. Gün · İçimdeki eleştirmen', 'video', 'Duygusal yük · Öz eleştirinin sesini tanımak ve yerine destekleyici bir iç ses koymak.', false),
  ('3166999b-6a79-5c47-8547-bdc309bbb2ee', (select id from public.courses where slug = 'yeni-sezon'), 7, '7. Gün · Geçmişin bugüne uzanan elleri', 'video', 'Duygusal yük · Geçmişte öğrendiklerimizin bugünkü tepkilerimizi nasıl yönlendirdiğini görmek.', false),
  ('97d2460a-8c6b-5aac-a3dc-b7222ed41d2a', (select id from public.courses where slug = 'yeni-sezon'), 8, '8. Gün · Bırakılacaklar listesi', 'video', 'Duygusal yük · Artık taşımak istemediğin bir inancı, alışkanlığı ya da rolü bilinçli olarak bırakmak.', false),
  ('ce20912b-4f56-5ded-9d20-6a119174d37b', (select id from public.courses where slug = 'yeni-sezon'), 9, '9. Gün · Ben kimim, şimdi?', 'video', 'Yeniden keşif · Rollerin (anne, eş, çalışan) altında kalan kimliğinle yeniden tanışmak.', false),
  ('67b43ca1-3643-57c9-82e6-7a3ebf5e2f78', (select id from public.courses where slug = 'yeni-sezon'), 10, '10. Gün · Değerlerimin pusulası', 'video', 'Yeniden keşif · Hayatında gerçekten önemli olan beş değeri seçmek ve sıralamak.', false),
  ('01e42027-4e41-5042-9652-1b96d2ba8c45', (select id from public.courses where slug = 'yeni-sezon'), 11, '11. Gün · Arzular ve “olmalı”lar', 'video', 'Yeniden keşif · İstediklerini, başkalarının senden beklediklerinden ayırmak.', false),
  ('8d81a100-4875-5561-8ba0-2581049f784c', (select id from public.courses where slug = 'yeni-sezon'), 12, '12. Gün · İhtiyaçlarım', 'video', 'Yeniden keşif · Duygusal, sosyal ve bedensel ihtiyaçlarını tanımak; onları dile getirmeye başlamak.', false),
  ('ea3ef0bf-3767-5c9b-a0b2-cbcaf2fb8a62', (select id from public.courses where slug = 'yeni-sezon'), 13, '13. Gün · Küçük tercihler, büyük işaretler', 'video', 'Yeniden keşif · Gündelik tercihlerin üzerinden “bana ne iyi geliyor?” sorusuna cevap aramak.', false),
  ('047afd70-8f1e-5e97-b96f-5b609c85c8ed', (select id from public.courses where slug = 'yeni-sezon'), 14, '14. Gün · Ertelenmiş hayallerim', 'video', 'Yeniden keşif · Yıllardır rafta bekleyen hayalleri gün ışığına çıkarmak.', false),
  ('67758d31-ea34-5752-a541-7e8aee2ef200', (select id from public.courses where slug = 'yeni-sezon'), 15, '15. Gün · Yeni ben portresi', 'video', 'Yeniden keşif · İlk yarının özetini çıkarmak ve kendine dair yeni bir tanım yazmak.', false),
  ('d6e6d78c-00c4-5ba9-ac76-0b4d5ab9ca78', (select id from public.courses where slug = 'yeni-sezon'), 16, '16. Gün · Karar vermek bir kas', 'video', 'Özerklik ve eylem · Küçük kararlarla başlayarak kendi kararlarına güvenmeyi yeniden öğrenmek.', false),
  ('b4d4f805-8c4e-5b9d-8bf3-c444de176294', (select id from public.courses where slug = 'yeni-sezon'), 17, '17. Gün · Sınır nedir, ne değildir?', 'video', 'Özerklik ve eylem · Sınırların duvar değil, ilişkileri koruyan çerçeveler olduğunu anlamak.', false),
  ('490c95e7-f9bd-566b-9599-707bdb619f09', (select id from public.courses where slug = 'yeni-sezon'), 18, '18. Gün · Hayır diyebilmek', 'video', 'Özerklik ve eylem · Suçluluk duymadan, net ve nazik bir “hayır” cümlesi kurmak.', false),
  ('21e1873c-a8b4-54d9-81e7-5bc3a7b88226', (select id from public.courses where slug = 'yeni-sezon'), 19, '19. Gün · Eski ilişkiyle yeni sınırlar', 'video', 'Özerklik ve eylem · Eski eşle ve ortak çevreyle iletişimde sağlıklı sınırlar belirlemek.', false),
  ('83420b7d-78d3-5ff3-bb95-db14394295a0', (select id from public.courses where slug = 'yeni-sezon'), 20, '20. Gün · Kendime izin veriyorum', 'video', 'Özerklik ve eylem · Keyif almaya, dinlenmeye ve kendin için harcamaya izin vermek.', false),
  ('5a580feb-b9eb-5c15-b872-18373d5795f1', (select id from public.courses where slug = 'yeni-sezon'), 21, '21. Gün · Alışkanlık değişiminin anatomisi', 'video', 'Özerklik ve eylem · Davranış değişikliğinin küçük ve tekrarlanan adımlarla nasıl kalıcı hâle geldiğini görmek.', false),
  ('90f9bb87-5746-5ab1-94b4-8156f7708b8c', (select id from public.courses where slug = 'yeni-sezon'), 22, '22. Gün · Engel çıktığında', 'video', 'Özerklik ve eylem · Aksilikleri başarısızlık değil, rotayı düzeltme fırsatı olarak ele almak.', false),
  ('91976751-98cd-5dfa-86a6-bce4ead643df', (select id from public.courses where slug = 'yeni-sezon'), 23, '23. Gün · Benim kurallarım', 'video', 'Özerklik ve eylem · Kendi hayatın için kısa ve sana ait bir yol haritası oluşturmak.', false),
  ('f518489b-e90a-50dc-897c-d7b91d9b734f', (select id from public.courses where slug = 'yeni-sezon'), 24, '24. Gün · Özgürlüğün tadı', 'video', 'Hayata dönüş · Yeni özgürlüğünü bir yük değil, bir alan olarak görmeye başlamak.', false),
  ('24dd7704-90be-5132-ac2c-bb1738713405', (select id from public.courses where slug = 'yeni-sezon'), 25, '25. Gün · Yalnız değil, bağımsız', 'video', 'Hayata dönüş · Yalnızlık duygusu ile yalnız kalabilme becerisi arasındaki farkı keşfetmek.', false),
  ('bf5f59a3-3586-514d-9b7b-ee85ed7e127c', (select id from public.courses where slug = 'yeni-sezon'), 26, '26. Gün · Yeni çevrem', 'video', 'Hayata dönüş · Sosyal bağlarını güçlendirmek ve yeni insanlarla tanışmanın küçük yollarını bulmak.', false),
  ('dbcb524b-e777-5c38-a787-1a9eeb3bc062', (select id from public.courses where slug = 'yeni-sezon'), 27, '27. Gün · İlk defalar', 'video', 'Hayata dönüş · Hiç denemediğin bir deneyimi seçmek ve takvimine yazmak.', false),
  ('8e7ff39b-a92e-566d-97b5-248220717f29', (select id from public.courses where slug = 'yeni-sezon'), 28, '28. Gün · Keyif bir ihtiyaçtır', 'video', 'Hayata dönüş · Gündelik hayata keyif ve oyunu geri getirmek.', false),
  ('93d4d3be-0be6-5e1a-af68-0ef220292c9e', (select id from public.courses where slug = 'yeni-sezon'), 29, '29. Gün · Geleceğimi tasarlıyorum', 'video', 'Hayata dönüş · Önümüzdeki bir yıl için gerçekçi ve ilham veren bir hayat tasarımı yapmak.', false),
  ('e58f3c7a-db58-5259-85cb-1c8ff4f9d7cc', (select id from public.courses where slug = 'yeni-sezon'), 30, '30. Gün · Sezon finali, yeni başlangıç', 'video', 'Hayata dönüş · 30 günü kutlamak, öğrendiklerini toplamak ve sıradaki adımı seçmek.', false)
on conflict (id) do nothing;

insert into public.courses (id, slug, title, subtitle, description, area, price_try, included_in_tier, instructor, outcomes, published, sort_order, cover_url) values (
  '883c608d-1266-5952-b8b1-7d9bc22c4015', 'kendini-de-bosama', 'Kendini de Boşama', 'Öz şefkat',
  'Ayrılığın ardından en sert eleştirmenimiz kendimiz olabiliyor. Bu eğitim, kendine acımadan ve kendini yargılamadan şefkatle yaklaşmayı öğretir.',
  'mind', 490, 'cool', 'Derya Billur Erez', '{}'::text[], false, 10, null
) on conflict (slug) do nothing;

insert into public.lessons (id, course_id, position, title, kind, description, is_preview) values
  ('8c05886f-a840-596f-81af-5839d3f09461', (select id from public.courses where slug = 'kendini-de-bosama'), 1, 'Öz şefkat nedir, ne değildir?', 'video', 'Öz şefkati kendine acıma ve kendini kayırmaktan ayırmak.', true),
  ('07cf3f05-1faa-5011-94e7-553473312a54', (select id from public.courses where slug = 'kendini-de-bosama'), 2, 'İç eleştirmeni tanımak', 'video', 'İç sesin cümlelerini fark etmek ve nereden geldiğini görmek.', false),
  ('10eaa510-5f87-568a-8715-0776dbfff074', (select id from public.courses where slug = 'kendini-de-bosama'), 3, 'Kendine dost olmak', 'video', 'Zor anlarda kendine bir arkadaş gibi davranmanın pratikleri.', false),
  ('076a2ca8-f40f-5978-8fa0-7852fdf01807', (select id from public.courses where slug = 'kendini-de-bosama'), 4, 'Hatalarımla barışmak', 'video', 'Geçmişteki kararlara bugünün bilgisiyle değil, o günün koşullarıyla bakmak.', false)
on conflict (id) do nothing;

insert into public.courses (id, slug, title, subtitle, description, area, price_try, included_in_tier, instructor, outcomes, published, sort_order, cover_url) values (
  'b29113d0-dd9c-5228-9334-9e14fa8962f4', 'ben-kimim-simdi', 'Ben Kimim, Şimdi?', 'Kimlik ve benlik',
  'Rollerin ve alışkanlıkların altında kalan kimliğinle yeniden tanışmak için bir yolculuk.',
  'me', 490, 'cool', 'Derya Billur Erez', '{}'::text[], false, 11, null
) on conflict (slug) do nothing;

insert into public.lessons (id, course_id, position, title, kind, description, is_preview) values
  ('2d3642ed-bfd5-5d77-986a-41b9be16f649', (select id from public.courses where slug = 'ben-kimim-simdi'), 1, 'Rollerin altındaki ben', 'video', 'Anne, eş, çalışan… Rollerin dışında kim olduğunu sormak.', true),
  ('1d70b548-d6c5-5bac-8307-9b7bfe37de00', (select id from public.courses where slug = 'ben-kimim-simdi'), 2, 'Değerlerim', 'video', 'Hayatına yön veren değerleri seçmek ve sıralamak.', false),
  ('87d364ff-da44-5ba1-9ea2-5b1131188635', (select id from public.courses where slug = 'ben-kimim-simdi'), 3, 'Tercihlerim kime ait?', 'video', 'Gerçek tercihlerini alışkanlıklardan ayırmak.', false),
  ('b9fb1851-afe5-5e3a-8078-22cb76eb16ff', (select id from public.courses where slug = 'ben-kimim-simdi'), 4, 'Yeni benliğimin taslağı', 'video', 'Kendine dair yeni ve sana ait bir tanım yazmak.', false)
on conflict (id) do nothing;

insert into public.courses (id, slug, title, subtitle, description, area, price_try, included_in_tier, instructor, outcomes, published, sort_order, cover_url) values (
  'fe6e1a51-4057-5d0b-ba76-02448b9cd78c', 'kafamin-icindeki-kalabalik', 'Kafamın İçindeki Kalabalık', 'Düşünce alışkanlıkları',
  'Bitmeyen iç konuşmaları, “keşke”leri ve felaket senaryolarını tanıyıp yavaşlatmayı öğreten bir eğitim.',
  'mind', 490, 'cool', 'Derya Billur Erez', '{}'::text[], false, 12, null
) on conflict (slug) do nothing;

insert into public.lessons (id, course_id, position, title, kind, description, is_preview) values
  ('e1f0eac8-e535-56b7-a043-f39fc8eba6b8', (select id from public.courses where slug = 'kafamin-icindeki-kalabalik'), 1, 'Ruminasyon döngüsü', 'video', 'Aynı düşüncelerin neden dönüp durduğunu anlamak.', true),
  ('2802ee5f-5d23-5a7b-8d3b-6cb8c85dd693', (select id from public.courses where slug = 'kafamin-icindeki-kalabalik'), 2, 'Otomatik düşünceler', 'video', 'Kendiliğinden gelen düşünceleri yakalamak ve sorgulamak.', false),
  ('87634312-710a-5448-baf9-c47860db5881', (select id from public.courses where slug = 'kafamin-icindeki-kalabalik'), 3, 'Felaket senaryolarını yeniden yazmak', 'video', 'Kaygı veren düşünceleri daha gerçekçi cümlelere dönüştürmek.', false),
  ('c8dce0aa-4ff0-548c-ba70-b48bfd6f4cf6', (select id from public.courses where slug = 'kafamin-icindeki-kalabalik'), 4, 'Zihne mola', 'video', 'Nefes ve dikkat pratikleriyle zihinsel gürültüyü azaltmak.', false)
on conflict (id) do nothing;

insert into public.courses (id, slug, title, subtitle, description, area, price_try, included_in_tier, instructor, outcomes, published, sort_order, cover_url) values (
  '7136f42b-65f0-560a-8e24-75c238c29b39', 'icimin-sozlugu', 'İçimin Sözlüğü', 'Duygusal farkındalık',
  'Duygularını tanımak, adlandırmak ve onlarla nasıl kalınacağını öğrenmek için bir eğitim.',
  'mind', 490, 'cool', 'Derya Billur Erez', '{}'::text[], false, 13, null
) on conflict (slug) do nothing;

insert into public.lessons (id, course_id, position, title, kind, description, is_preview) values
  ('40b60eef-d586-568b-a9b8-e1709b02fec5', (select id from public.courses where slug = 'icimin-sozlugu'), 1, 'Duyguların haritası', 'video', 'Temel duyguları ve bedendeki izlerini tanımak.', true),
  ('50507e84-d24c-5fef-8581-7b4b8cde7c48', (select id from public.courses where slug = 'icimin-sozlugu'), 2, 'Çelişkili duygular', 'video', 'Aynı anda özlem ve rahatlama hissetmenin normal olduğunu görmek.', false),
  ('9a5a3c75-b4a9-5e07-a4a8-89b560fe1d3b', (select id from public.courses where slug = 'icimin-sozlugu'), 3, 'Duyguyu adlandırmak', 'video', 'Adı konan duygunun nasıl yumuşadığını deneyimlemek.', false),
  ('c7ffecf4-c9ff-5b99-9f2e-9b8b5c72e234', (select id from public.courses where slug = 'icimin-sozlugu'), 4, 'Duyguyla kalmak', 'video', 'Bastırmadan ve kapılmadan duyguya alan açmak.', false)
on conflict (id) do nothing;

insert into public.courses (id, slug, title, subtitle, description, area, price_try, included_in_tier, instructor, outcomes, published, sort_order, cover_url) values (
  '7be6deda-82cd-50e0-832f-408ae5111a4e', 'kendimden-izinliyim', 'Kendimden İzinliyim', 'Özerklik ve kişisel sınırlar',
  'Karar vermek, sınır koymak ve kendine izin vermek üzerine uygulamalı bir eğitim.',
  'me', 490, 'cool', 'Derya Billur Erez', '{}'::text[], false, 14, null
) on conflict (slug) do nothing;

insert into public.lessons (id, course_id, position, title, kind, description, is_preview) values
  ('4823b995-3f78-5d0d-94c8-59948407b680', (select id from public.courses where slug = 'kendimden-izinliyim'), 1, 'Sınırların dili', 'video', 'Sınırların ilişkileri koruyan çerçeveler olduğunu anlamak.', true),
  ('096030f4-847d-5ddd-b793-50fa4927ac91', (select id from public.courses where slug = 'kendimden-izinliyim'), 2, 'Net ve nazik bir hayır', 'video', 'Suçluluk duymadan hayır demenin yolları.', false),
  ('2e8ac493-2434-5da2-bd5e-f0d4b5c3677e', (select id from public.courses where slug = 'kendimden-izinliyim'), 3, 'Kendine izin vermek', 'video', 'Dinlenmeye, keyfe ve kendin için zamana izin vermek.', false),
  ('89bcb5be-31a4-5466-afc1-085ff347960e', (select id from public.courses where slug = 'kendimden-izinliyim'), 4, 'Kendi kararlarım', 'video', 'Küçük kararlarla başlayarak kendine güveni yeniden inşa etmek.', false)
on conflict (id) do nothing;

insert into public.courses (id, slug, title, subtitle, description, area, price_try, included_in_tier, instructor, outcomes, published, sort_order, cover_url) values (
  'd869fca9-0fa6-5799-b9e8-4c9af18e56bd', 'yalniz-degil-bagimsiz', 'Yalnız Değil, Bağımsız', 'Sosyal ilişkiler ve yalnızlık',
  'Yalnızlık duygusunu anlamak, yalnız kalabilmeyi öğrenmek ve yeni sosyal bağlar kurmak için bir eğitim.',
  'social', 490, 'cool', 'Derya Billur Erez', '{}'::text[], false, 15, null
) on conflict (slug) do nothing;

insert into public.lessons (id, course_id, position, title, kind, description, is_preview) values
  ('5963d4ee-b7dc-5f3e-b672-3bc45f120a94', (select id from public.courses where slug = 'yalniz-degil-bagimsiz'), 1, 'Yalnızlık ve yalnız kalmak', 'video', 'İkisi arasındaki farkı keşfetmek.', true),
  ('a5c0c9a3-688f-596c-98b7-c7e83e0eb700', (select id from public.courses where slug = 'yalniz-degil-bagimsiz'), 2, 'Kendimle vakit geçirmek', 'video', 'Tek başına keyifli zaman geçirmenin küçük ritüelleri.', false),
  ('2949f959-3615-55ab-9786-7468432adf4c', (select id from public.courses where slug = 'yalniz-degil-bagimsiz'), 3, 'Çevremi yeniden kurmak', 'video', 'Var olan bağları güçlendirmek ve yeni insanlarla tanışmak.', false),
  ('097259fb-4fc9-5d78-a927-fb2247bc22a8', (select id from public.courses where slug = 'yalniz-degil-bagimsiz'), 4, 'Yeni arkadaşlıklar', 'video', 'Yetişkinlikte arkadaş edinmenin cesaretli adımları.', false)
on conflict (id) do nothing;

insert into public.courses (id, slug, title, subtitle, description, area, price_try, included_in_tier, instructor, outcomes, published, sort_order, cover_url) values (
  '6c24214b-62e7-5c9d-b9f9-016c44d3db45', 'ozgurlugu-kullanma-kilavuzu', 'Özgürlüğü Kullanma Kılavuzu', 'Yaşam tasarımı ve yeni deneyimler',
  'Yeni özgürlüğünü bir yük değil, bir alan olarak kullanmak; hayatını yeni deneyimlerle tasarlamak.',
  'experience', 490, 'cool', 'Derya Billur Erez', '{}'::text[], false, 16, null
) on conflict (slug) do nothing;

insert into public.lessons (id, course_id, position, title, kind, description, is_preview) values
  ('6d199154-7dd9-5a03-a88d-f2e7563f4362', (select id from public.courses where slug = 'ozgurlugu-kullanma-kilavuzu'), 1, 'Özgürlük bir alan', 'video', 'Boşluk hissini bir olasılık alanına dönüştürmek.', true),
  ('a9d26757-8873-55bd-8b78-f6c90899a039', (select id from public.courses where slug = 'ozgurlugu-kullanma-kilavuzu'), 2, 'Ertelenmiş hayaller', 'video', 'Raftaki hayalleri gün ışığına çıkarmak.', false),
  ('4d75235e-3fd6-523c-8eb8-ec183d028416', (select id from public.courses where slug = 'ozgurlugu-kullanma-kilavuzu'), 3, 'İlk defalar listesi', 'video', 'Hiç denemediğin deneyimleri seçip takvimine yazmak.', false),
  ('e70af155-129f-5687-84c4-211205b9a481', (select id from public.courses where slug = 'ozgurlugu-kullanma-kilavuzu'), 4, 'Bir yıllık hayat tasarımı', 'video', 'Gerçekçi ve ilham veren bir yol haritası çizmek.', false)
on conflict (id) do nothing;

insert into public.courses (id, slug, title, subtitle, description, area, price_try, included_in_tier, instructor, outcomes, published, sort_order, cover_url) values (
  '1b9d9e75-94f1-5804-9050-67c8a78dc015', 'hareket', 'Hareket', 'Performans değil, keyif · 30–40 dakikalık ev antrenmanı',
  'Yoğun bir hayatın içinde, evde ya da dışarıda, kısa sürede tamamlanan ve gerçekten işe yarayan antrenmanlar. Bir mat, iki su şişesi ve kendine ayırdığın yarım saat. Gizem’in 23 yıllık spor deneyiminden (CrossFit, HYROX, koşu, fitness) süzülen, beş bölümlük tek akış: ısınma, alt vücut, üst vücut, core ve esneme. Vaktin azsa ısınma, tek bir bölüm ve esnemeyle 15–20 dakikada bitirebilirsin.

Önemli: Spor geçmişi olmayanlar, bilinen bir rahatsızlığı, sakatlığı, ameliyat geçmişi ya da hamilelik gibi özel bir durumu olanlar başlamadan önce doktoruna danışmalıdır. Bu seri kişisel deneyime dayanır; tıbbi ya da profesyonel antrenörlük tavsiyesi yerine geçmez. Keskin ağrı, baş dönmesi, göğüs ağrısı ya da nefes darlığı hissedersen hemen dur.',
  'sport', 0, null, 'Gizem Güneşdoğdu', array['Haftada 3 gün, 30–40 dakikalık sürdürülebilir bir antrenman düzeni', 'Kademeli yüklenmeyle (progressive overload) her hafta küçük bir adım', 'Pahalı ekipman ya da spor salonu olmadan, evinin konforunda', 'Gelişimini haftalık takip tablosuyla görmek']::text[], true, 3, 'https://notdulbutcool.com/media/egitim/hareket-kapak.jpg'
) on conflict (slug) do nothing;

insert into public.lessons (id, course_id, position, title, kind, description, is_preview) values
  ('7165cd16-b13e-562b-9a35-b376af1a1919', (select id from public.courses where slug = 'hareket'), 1, 'Hareket rehberi (PDF)', 'pdf', 'Serinin yol haritası: bu seri kimden kime, kademeli yüklenmenin mantığı, beş bölümün yapısı, pratik ipuçları ve 8 haftalık gelişim takip tablosu. Yazdırıp buzdolabına asabilirsin.', true),
  ('4efa6420-adbc-5747-9dbd-52de9fa5fbb4', (select id from public.courses where slug = 'hareket'), 2, 'Başlamadan önce · Konfor alanından çıkıyoruz, evimizin konforunda', 'video', 'Vücut aynı egzersizi hep aynı dirençle yaptığında ona alışır ve gelişim durur. Bu yüzden her hafta küçük ama düzenli bir adım atıyoruz: 1) ağırlıksız başla, 2) tekrarı artır, 3) seti artır, 4) ağırlığı artır, 5) direnci artır, 6) tempoyu yavaşlat. Her basamak, bir öncekini rahat yapabildiğinde gelir.

Önemli: Spor geçmişi olmayanlar, bilinen bir rahatsızlığı, sakatlığı, ameliyat geçmişi ya da hamilelik gibi özel bir durumu olanlar başlamadan önce doktoruna danışmalıdır. Bu seri kişisel deneyime dayanır; tıbbi ya da profesyonel antrenörlük tavsiyesi yerine geçmez. Keskin ağrı, baş dönmesi, göğüs ağrısı ya da nefes darlığı hissedersen hemen dur.', true),
  ('88750a22-9762-5456-8ea7-09daa74ce155', (select id from public.courses where slug = 'hareket'), 3, '01 · Ön bilgi ve ısınma (5–7 dk)', 'video', 'Eklemleri hazırlar, kalp atışını kademeli yükseltir, sakatlanma riskini azaltır. Hiçbir bölüme ısınmadan geçme.

Örnek hareketler: boyun, omuz ve kalça çevirmeleri, yerinde yürüyüş, hafif squat.', false),
  ('0709aa8d-9516-5be7-855b-aa53e03e5dee', (select id from public.courses where slug = 'hareket'), 4, '02 · Alt vücut (8–10 dk)', 'video', 'Vücudun en büyük kas grupları. Gün boyu oturmanın etkisini dengeler, metabolizmayı destekler.

Örnek hareketler: squat, lunge, kalça köprüsü, calf raise.', false),
  ('8f6fd935-c5d8-5170-a0ae-e2a0698741eb', (select id from public.courses where slug = 'hareket'), 5, '03 · Üst vücut (8–10 dk)', 'video', 'Göğüs, sırt, omuz ve kollar. Masa başı duruşunu düzeltmeye, omuzları açmaya yardımcı olur.

Örnek hareketler: şınav, dambıl row, omuz press, biceps curl. Su şişesi ilk dambılın olabilir.', false),
  ('a902dba6-ec49-504e-b2d8-47fd0cf38efb', (select id from public.courses where slug = 'hareket'), 6, '04 · Core (5–7 dk)', 'video', 'Karın ve gövde dengesi. Belin ve sırtın en iyi koruyucusudur, tüm hareketlerin temelidir.

Örnek hareketler: plank, dead bug, bisiklet crunch, yan plank. Nefesini tutma: zorlandığın anda nefes ver.', false),
  ('2ff97f82-0e7d-56dd-9ca1-2078aff1afec', (select id from public.courses where slug = 'hareket'), 7, '05 · Esneme (5 dk)', 'video', 'Soğuma ve esneklik. Kasları gevşetir, ertesi günkü tutukluğu azaltır.

Örnek hareketler: bacak arkası, kalça, göğüs ve omuz esnemeleri. Mükemmel antrenman yoktur, yapılan antrenman vardır.', false)
on conflict (id) do nothing;

insert into public.courses (id, slug, title, subtitle, description, area, price_try, included_in_tier, instructor, outcomes, published, sort_order, cover_url) values (
  '513db0f1-d4ac-5d1e-a1bf-05ffca072976', 'pencereyi-bul', 'Pencereyi Bul', 'Beslenme rehberi · aralıklı oruç, 7 günlük menü, 17 tarif',
  'Yoğun bir hayatın, iş günlerinin, okul saatlerinin ve sosyal davetlerin arasında bedenini yormadan, yemeği hayatının merkezine koymadan nasıl beslenebilirsin? Gizem’in kendi yolculuğu, araştırmaların söyledikleri ve hemen deneyebileceğin sakin bir aralıklı oruç düzeni. Yasak liste yok.

Önce şunu bil: Bu içerik bir diyetisyen ya da hekim programı değildir. Hamilelik/emzirme, diyabet, yeme bozukluğu geçmişi, kronik hastalık ya da aç karnına alınması gereken ilaçlar gibi durumlarda aralıklı oruca başlamadan önce hekimine danış.',
  'sport', 0, null, 'Gizem Güneşdoğdu', array['Takvimine uyan yeme pencereni seçmek (12:12, 14:10 ya da 16:8)', 'Kalori saymadan, avuç yöntemiyle porsiyon belirlemek', 'Aç kalmadan, ölçülü bir kalori açığı ve yeterli proteinle beslenmek', '7 günlük örnek menü ve 35 dakikanın altında 17 pratik tarif']::text[], true, 4, 'https://notdulbutcool.com/media/egitim/beslenme-kapak.jpg'
) on conflict (slug) do nothing;

insert into public.lessons (id, course_id, position, title, kind, description, is_preview) values
  ('471a66e8-8b04-54b3-9fdb-943647139954', (select id from public.courses where slug = 'pencereyi-bul'), 1, 'Pencereyi Bul · Beslenme rehberi (PDF, ~20 dk okuma)', 'pdf', 'İçinde: Gizem’in hikâyesi, “aralıklı oruç herkes için değil” kontrol listesi, aralıklı oruç nedir ve bilim ne diyor, kendi pencereni bulma (12:12 · 14:10 · 16:8), pencereyi açarken ve kapatırken, sağlıklı kalori açığı, avuç yöntemi, zamanı olmayanlar için beş pratik, 7 günlük örnek menü ve 17 tarif.', true)
on conflict (id) do nothing;
