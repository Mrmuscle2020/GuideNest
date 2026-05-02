import 'package:flutter/material.dart';

import '../features/home/home_shell.dart';
import 'theme.dart';

class ManualApp extends StatelessWidget {
  const ManualApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '电子说明书',
      theme: buildAppTheme(),
      home: const HomeShell(),
    );
  }
}

