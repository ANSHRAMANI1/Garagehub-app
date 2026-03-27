import 'dart:typed_data';

import 'pdf_download_helper_stub.dart'
    if (dart.library.io) 'pdf_download_helper_io.dart'
    if (dart.library.html) 'pdf_download_helper_web.dart'
    as helper;

Future<String?> saveFileBytes(
  Uint8List bytes,
  String fileName, {
  String mimeType = 'application/octet-stream',
}) {
  return helper.saveFileBytes(bytes, fileName, mimeType: mimeType);
}

Future<String?> savePdfBytes(Uint8List bytes, String fileName) {
  return saveFileBytes(bytes, fileName, mimeType: 'application/pdf');
}
