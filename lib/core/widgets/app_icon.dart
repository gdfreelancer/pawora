import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';

class AppIcon extends StatelessWidget {
  const AppIcon(this.data, {super.key, this.size = 20, this.color = AppColors.textMuted});
  final IconData data;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Icon(data, size: size, color: color);
}

abstract final class PaworaIcons {
  static const paw = LucideIcons.pawPrint;
  static const owner = LucideIcons.heart;
  static const doctor = LucideIcons.stethoscope;
  static const settings = LucideIcons.settings2;
  static const calendar = LucideIcons.calendarDays;
  static const health = LucideIcons.heartPulse;
  static const search = LucideIcons.search;
  static const add = LucideIcons.plus;
  static const back = LucideIcons.arrowLeft;
  static const next = LucideIcons.arrowRight;
  static const close = LucideIcons.x;
  static const check = LucideIcons.check;
}
