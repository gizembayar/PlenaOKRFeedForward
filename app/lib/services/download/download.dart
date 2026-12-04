/// Metin dosyasını kullanıcıya indirir (web: tarayıcı indirmesi).
/// Mobilde dosya indirme yerine panoya kopyalama kullanılır.
library;

export 'download_stub.dart' if (dart.library.js_interop) 'download_web.dart';
