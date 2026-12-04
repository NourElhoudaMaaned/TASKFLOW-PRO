
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/taskflow_app.dart';
import 'core/network/injection_container.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  InjectionContainer.init();

  runApp(
    const ProviderScope(
      child: TaskFlowApp(),
    ),
  );
}
