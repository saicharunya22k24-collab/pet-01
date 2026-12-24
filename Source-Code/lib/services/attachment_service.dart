import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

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

    if (file.path == null) return null;
    final picked = File(file.path!);
    final docs = await getApplicationDocumentsDirectory();
    final safePetDir = Directory(p.join(docs.path, 'certificates', petId));
    await safePetDir.create(recursive: true);

    final fileName = '${const Uuid().v4()}.$ext';
    final dest = await picked.copy(p.join(safePetDir.path, fileName));
    return dest.path;
  }
}
