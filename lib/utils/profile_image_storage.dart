
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

import 'profile_image_storage_stub.dart'
    if (dart.library.io) 'profile_image_storage_io.dart'
    if (dart.library.html) 'profile_image_storage_web.dart'
    as platform;

Future<String> saveProfileImage(XFile image) async {
  return await platform.saveProfileImage(image);
}

Future<Uint8List> loadProfileImage(String path) async {
  return await platform.loadProfileImage(path);
}
