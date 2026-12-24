import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/pet_health_provider.dart';
import 'repositories/pet_repository.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = PetRepository();
  await repo.init();
  await NotificationService().init();

  runApp(
    ChangeNotifierProvider(
      create: (_) => PetHealthProvider(repo)..loadAll(),
      child: const PetHealthApp(),
    ),
  );
}
