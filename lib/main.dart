import 'package:flutter/material.dart';
import 'app/app.dart';
import 'core/data/demo_data.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  DemoData.seed();
  runApp(const PaworaApp());
}
