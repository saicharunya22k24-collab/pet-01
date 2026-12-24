import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

Future<String?> saveCertificateToDisk({
  required String petId,
  required String? sourcePath,
  required String ext,
}) async {
  if (sourcePath == null) return null;
  final picked = File(sourcePath);
  final docs = await getApplicationDocumentsDirectory();
  final safePetDir = Directory(p.join(docs.path, 'certificates', petId));
  await safePetDir.create(recursive: true);

  final fileName = '${const Uuid().v4()}.$ext';
  final dest = await picked.copy(p.join(safePetDir.path, fileName));
  return dest.path;
}
