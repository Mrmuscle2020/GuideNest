import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'core/repositories/in_memory_manual_repository.dart';
import 'features/home/library_controller.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => LibraryController(
        repository: InMemoryManualRepository(),
      )..initialize(),
      child: const ManualApp(),
    ),
  );
}

