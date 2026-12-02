import 'package:flutter/material.dart';
import 'app/app.dart';
import 'core/data/demo_data.dart';
import 'core/notifications/reminder_notification_service.dart';
import 'core/notifications/reminder_settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ReminderSettingsStore.instance.load();
  await ReminderNotificationService.instance.initialize();
  DemoData.seed();
  runApp(const PaworaApp());
}
