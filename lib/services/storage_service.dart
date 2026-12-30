import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  FirebaseStorage get _storage => FirebaseStorage.instance;

  Future<String> uploadReportImageBytes({
    required Uint8List bytes,
    required String reportId,
    required String extension,
  }) async {
    final ext = extension.toLowerCase();
    final ref = _storage.ref().child('report_images').child('$reportId.$ext');
    final uploadTask = await ref.putData(
      bytes,
      SettableMetadata(contentType: _contentType(ext)),
    );
    return await uploadTask.ref.getDownloadURL();
  }

  String _contentType(String ext) {
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'heic':
        return 'image/heic';
      default:
        return 'image/jpeg';
    }
  }
}

