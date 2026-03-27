import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

Future<String?> saveFileBytes(
  Uint8List bytes,
  String fileName, {
  String mimeType = 'application/octet-stream',
}) async {
  final String _ = mimeType;
  Directory? directory;
  try {
    directory = await getDownloadsDirectory();
  } catch (_) {
    directory = null;
  }
  directory ??= await getApplicationDocumentsDirectory();

  if (!directory.existsSync()) {
    await directory.create(recursive: true);
  }

  final File file = File('${directory.path}/$fileName');
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

Future<String?> savePdfBytes(Uint8List bytes, String fileName) async {
  return saveFileBytes(bytes, fileName, mimeType: 'application/pdf');
}
