
import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

Future<String> saveProfileImage(XFile image) async {
  final directory = await getApplicationDocumentsDirectory();

  final extension = image.name.contains('.')
      ? image.name.split('.').last
      : 'jpg';

  final fileName =
      'profile_${DateTime.now().millisecondsSinceEpoch}.$extension';

  final savedFile = await File(image.path).copy(
    '${directory.path}/$fileName',
  );

  return savedFile.path;
}

Future<Uint8List> loadProfileImage(String path) async {
  final file = File(path);

  if (!await file.exists()) {
    throw Exception('File foto profil tidak ditemukan');
  }

  return file.readAsBytes();
}
