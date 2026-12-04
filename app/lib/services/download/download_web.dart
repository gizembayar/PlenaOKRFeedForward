import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Tarayıcıda Blob oluşturup indirme bağlantısını tetikler.
bool downloadText(
  String fileName,
  String content, {
  String mimeType = 'text/csv',
}) {
  final blob = web.Blob(
    [content.toJS].toJS,
    web.BlobPropertyBag(type: '$mimeType;charset=utf-8'),
  );
  final url = web.URL.createObjectURL(blob);
  final a = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName
    ..style.display = 'none';
  web.document.body?.append(a);
  a.click();
  a.remove();
  web.URL.revokeObjectURL(url);
  return true;
}
