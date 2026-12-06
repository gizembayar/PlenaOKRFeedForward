/// KVKK aydınlatma metni ve ticari elektronik ileti onayı.
///
/// ⚠️ Yayına almadan önce:
///   1. [DataController] bilgilerini şirketin gerçek bilgileriyle doldurun.
///   2. Metni bir hukukçuya kontrol ettirin (özellikle yurt dışı aktarım ve
///      saklama süreleri).
library;

class DataController {
  const DataController({
    required this.title,
    required this.address,
    required this.email,
    this.mersis,
  });

  final String title;
  final String address;
  final String email;
  final String? mersis;
}

/// Veri sorumlusu bilgileri — GERÇEK BİLGİLERLE DEĞİŞTİRİN.
const dataController = DataController(
  title: '[Şirket unvanı]',
  address: '[Şirket adresi]',
  email: '[kvkk e-posta adresi]',
);

const kvkkUpdated = '6 Aralık 2026';

class LegalSection {
  const LegalSection(this.title, this.paragraphs, {this.bullets = const []});
  final String title;
  final List<String> paragraphs;
  final List<String> bullets;
}

List<LegalSection> kvkkSections() => [
  LegalSection('1. Veri sorumlusu', [
    '6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca kişisel '
        'verileriniz, veri sorumlusu sıfatıyla ${dataController.title} '
        '(“NOT DUL, BUT COOL.” veya “biz”) tarafından aşağıda açıklanan '
        'kapsamda işlenmektedir.',
    'Adres: ${dataController.address}\nE-posta: ${dataController.email}'
        '${dataController.mersis != null ? '\nMERSİS: ${dataController.mersis}' : ''}',
  ]),
  const LegalSection(
    '2. Hangi kişisel verilerinizi işliyoruz?',
    ['Yalnızca hizmeti sunmak için gerekli verileri topluyoruz:'],
    bullets: [
      'Kimlik: ad, soyad (ya da size nasıl hitap edeceğimiz).',
      'İletişim: e-posta adresi.',
      'Müşteri işlem: üyelik tipi, satın aldığınız eğitimler, ders ilerlemeniz, '
          'kaydettiğiniz içerikler ve haftalık hedefleriniz.',
      'Tercih bilgileri (“Benim Hayatım”): ilgi alanlarınız, uygun zamanlarınız, '
          'bütçe tercihiniz, şehir ve etkinliklere yalnız ya da çocukla katılma tercihiniz.',
      'İşlem güvenliği: oturum bilgileri, giriş zamanları ve teknik kayıtlar.',
      'Pazarlama: yalnızca onay vermeniz hâlinde e-posta ile ileti alma tercihiniz.',
      'Ödeme: kart bilgileriniz bize ulaşmaz; ödemeler Stripe tarafından işlenir. '
          'Biz yalnızca ödemenin sonucunu ve fatura için gerekli bilgileri görürüz.',
    ],
  ),
  const LegalSection('Özel nitelikli veriler', [
    'Sağlık bilgisi, boşanma gerekçesi, eski eşinize ait bilgiler gibi özel '
        'nitelikli ya da hassas verileri talep etmiyoruz. Lütfen bu tür bilgileri '
        'formlara yazmayın.',
  ]),
  const LegalSection(
    '3. Verilerinizi hangi amaçlarla işliyoruz?',
    [],
    bullets: [
      'Üyelik hesabınızı oluşturmak ve yönetmek.',
      'Size uygun öneriler (etkinlik, eğitim, içerik) sunmak.',
      'Satın aldığınız eğitimlere erişim sağlamak ve ilerlemenizi kaydetmek.',
      'Ücretsiz rehber taleplerinizi karşılamak.',
      'Üyelik ve eğitim ödemelerini almak, fatura düzenlemek.',
      'Talep ve şikâyetlerinizi yanıtlamak.',
      'Bilgi güvenliğini sağlamak, kötüye kullanımı önlemek.',
      'Onay vermeniz hâlinde yeni rehber, etkinlik ve buluşmalardan haberdar etmek.',
      'Yasal yükümlülüklerimizi yerine getirmek.',
    ],
  ),
  const LegalSection(
    '4. Hukuki sebepler',
    [
      'Kişisel verileriniz KVKK’nın 5. maddesindeki şu hukuki sebeplere dayanılarak işlenir:',
    ],
    bullets: [
      'Bir sözleşmenin kurulması veya ifası (üyelik, eğitim satın alma, rehber talebi) — m.5/2-c',
      'Kanuni yükümlülüklerimiz (fatura, vergi mevzuatı) — m.5/2-ç',
      'Temel hak ve özgürlüklerinize zarar vermemek kaydıyla meşru menfaatlerimiz '
          '(hizmet güvenliği, kötüye kullanımın önlenmesi) — m.5/2-f',
      'Ticari elektronik iletiler için açık rızanız (6563 sayılı Kanun) — m.5/1',
    ],
  ),
  const LegalSection(
    '5. Verileriniz kimlere aktarılır?',
    [
      'Verilerinizi satmıyoruz ve reklam amacıyla üçüncü kişilerle paylaşmıyoruz. '
          'Hizmeti sunabilmek için yalnızca aşağıdaki hizmet sağlayıcılarla, '
          'gerekli olduğu ölçüde paylaşıyoruz:',
    ],
    bullets: [
      'Veritabanı, kimlik doğrulama ve dosya depolama: Supabase (sunucular Avrupa Birliği / Almanya).',
      'Ödeme altyapısı: Stripe.',
      'Web sitesinin barındırılması: GitHub Pages.',
      'Yasal zorunluluk hâlinde yetkili kamu kurum ve kuruluşları.',
    ],
  ),
  const LegalSection('Yurt dışına aktarım', [
    'Yukarıdaki hizmet sağlayıcıların sunucuları yurt dışında bulunduğundan '
        'verileriniz yurt dışına aktarılabilmektedir. Bu aktarım KVKK’nın 9. maddesi '
        've ilgili mevzuat kapsamında öngörülen güvenceler (standart sözleşmeler '
        'gibi) çerçevesinde gerçekleştirilir.',
  ]),
  const LegalSection('6. Verileriniz nasıl toplanır?', [
    'Verileriniz; web sitemiz ve mobil uygulamamızdaki kayıt, rehber, “Benim Hayatım” '
        've satın alma formları aracılığıyla, elektronik ortamda ve tamamen ya da '
        'kısmen otomatik yollarla toplanır.',
  ]),
  const LegalSection(
    '7. Ne kadar süre saklıyoruz?',
    [],
    bullets: [
      'Üyelik bilgileri: üyeliğiniz süresince ve hesabınızı silmenizden sonra yasal '
          'zamanaşımı süreleri boyunca.',
      'Fatura ve ödeme kayıtları: vergi mevzuatının öngördüğü süre (10 yıl).',
      'Rehber talepleri: talebinizden itibaren en fazla 2 yıl ya da silinmesini '
          'istediğiniz ana kadar.',
      'E-posta izni: onayınızı geri alana kadar; geri alındığında ileti gönderimi durur.',
    ],
  ),
  const LegalSection(
    '8. Haklarınız',
    ['KVKK’nın 11. maddesi uyarınca bize başvurarak:'],
    bullets: [
      'Kişisel verilerinizin işlenip işlenmediğini öğrenme,',
      'İşlenmişse buna ilişkin bilgi talep etme,',
      'İşlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme,',
      'Yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme,',
      'Eksik veya yanlış işlenmişse düzeltilmesini isteme,',
      'KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini isteme,',
      'Düzeltme ve silme işlemlerinin, verilerin aktarıldığı üçüncü kişilere bildirilmesini isteme,',
      'Münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç '
          'çıkmasına itiraz etme,',
      'Kanuna aykırı işleme sebebiyle zarara uğramanız hâlinde zararın giderilmesini talep etme',
    ],
  ),
  LegalSection('9. Başvuru', [
    'Taleplerinizi ${dataController.email} adresine kayıtlı e-posta adresinizden '
        'ya da ${dataController.address} adresine yazılı olarak iletebilirsiniz. '
        'Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır.',
  ]),
  const LegalSection('Çerezler ve yerel depolama', [
    'Sitemiz reklam veya takip çerezi kullanmaz. Oturumunuzun açık kalması ve '
        'tercihlerinizin hatırlanması için tarayıcınızın yerel depolama alanı '
        'kullanılır; bu, hizmetin çalışması için zorunludur.',
  ]),
];

/// İsteğe bağlı e-posta izni kutusunun açıklaması (6563 sayılı Kanun / İYS).
const marketingConsentText =
    'Yeni rehberler, eğitimler, etkinlikler ve buluşmalar hakkında NOT DUL, BUT COOL. '
    'tarafından e-posta ile ticari elektronik ileti gönderilmesine onay veriyorum. '
    'Onayımı dilediğim zaman iletilerdeki bağlantıdan ya da '
    'e-posta ile başvurarak geri alabilirim.';
