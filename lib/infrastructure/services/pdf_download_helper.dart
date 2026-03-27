import 'dart:typed_data';

import 'pdf_download_helper_stub.dart'
    if (dart.library.io) 'pdf_download_helper_io.dart'
    if (dart.library.html) 'pdf_download_helper_web.dart'
    as helper;

Future<String?> savePdfBytes(Uint8List bytes, String fileName) {
  return helper.savePdfBytes(bytes, fileName);
}
