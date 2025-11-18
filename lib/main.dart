import 'package:flutter/material.dart';
import 'app.dart';
import 'core/injection/injection_container.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize dependencies
  await initializeDependencies();

  runApp(const MyApp());
}