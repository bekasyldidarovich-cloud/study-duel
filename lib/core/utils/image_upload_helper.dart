import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class ImageUploadHelper {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadCardImage({
    required String uid,
    required File file,
    required String fileName,
  }) async {
    final ref = _storage.ref('card_images/$uid/$fileName');
    await ref.putFile(file);
    return ref.getDownloadURL();
  }
}
