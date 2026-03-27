// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:convert';
import 'dart:typed_data';
import 'dart:html' as html;

Future<String?> saveFileBytes(
  Uint8List bytes,
  String fileName, {
  String mimeType = 'application/octet-stream',
}) async {
  final String base64Data = base64Encode(bytes);
  final String href = 'data:$mimeType;base64,$base64Data';

  final html.AnchorElement anchor = html.AnchorElement(href: href)
    ..download = fileName
    ..style.display = 'none';

  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove();

  return fileName;
}

Future<String?> savePdfBytes(Uint8List bytes, String fileName) async {
  return saveFileBytes(bytes, fileName, mimeType: 'application/pdf');
}
