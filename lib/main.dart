import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app/app.dart';
import 'bloc_observer.dart';
import 'injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Service Locator
  await di.init();

  // Setup Bloc Observer
  Bloc.observer = SimpleBlocObserver();

  runApp(const App());
}
