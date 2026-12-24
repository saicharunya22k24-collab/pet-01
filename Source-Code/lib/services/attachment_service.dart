import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'attachment_storage_stub.dart'
    if (dart.library.io) 'attachment_storage_io.dart';

class AttachmentService {
  static const maxBytes = 10 * 1024 * 1024; // 10 MB
  static const allowedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];

  Future<String?> pickAndSaveCertificate(String petId) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
      withData: kIsWeb,
    );
    if (result == null) return null;

    final file = result.files.single;
    if (file.size > maxBytes) {
      throw Exception('Certificate file must be 10 MB or smaller.');
    }

    final ext = (file.extension ?? '').toLowerCase();
    if (!allowedExtensions.contains(ext)) {
      throw Exception('Unsupported file type: .$ext');
    }

    if (kIsWeb) {
      return 'web-attachment://${const Uuid().v4()}/$ext/${file.name}';
    }

    return saveCertificateToDisk(
      petId: petId,
      sourcePath: file.path,
      ext: ext,
    );
  }
}
