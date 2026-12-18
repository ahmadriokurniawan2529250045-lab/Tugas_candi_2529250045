
import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

Future<String> saveProfileImage(XFile image) async {
  final bytes = await image.readAsBytes();

  if (bytes.isEmpty) {
    throw Exception('Gambar kosong');
  }

  return 'base64:${base64Encode(bytes)}';
}

Future<Uint8List> loadProfileImage(String path) async {
  if (!path.startsWith('base64:')) {
    throw Exception('Format foto profil web tidak valid');
  }

  return base64Decode(path.substring(7));
}
