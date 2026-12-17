import 'package:material_ui/material_ui.dart';

import '../logic/service_status.dart';

class AppColors {
  AppColors._();
  static const navy = Color(0xFF14213D);
  static const orange = Color(0xFFF97316);
}

ThemeData buildLightTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.navy,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.navy,
    onPrimary: Colors.white,
    secondary: AppColors.orange,
    onSecondary: const Color(0xFF1F1300),
    surface: Colors.white,
    onSurface: const Color(0xFF17212B),
    onSurfaceVariant: const Color(0xFF64707D),
    outlineVariant: const Color(0xFFD9E0E6),
    error: const Color(0xFFDC3E3E),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFFF3F5F7),
  );
}

ThemeData buildDarkTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.navy,
    brightness: Brightness.dark,
  ).copyWith(
    primary: const Color(0xFF6E8FC7),
    onPrimary: const Color(0xFF0B1220),
    secondary: const Color(0xFFFB923C),
    onSecondary: const Color(0xFF1F1300),
    surface: const Color(0xFF182027),
    onSurface: const Color(0xFFF4F7FA),
    onSurfaceVariant: const Color(0xFFAAB6C2),
    outlineVariant: const Color(0xFF2B3640),
    error: const Color(0xFFFF6B6B),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFF101419),
  );
}

AppBar buildAppBar(BuildContext context, String title,
    {List<Widget>? actions}) {
  return AppBar(
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    surfaceTintColor: Colors.transparent,
    scrolledUnderElevation: 0,
    actions: actions,
  );
}

InputDecoration fieldDecoration(
  BuildContext context, {
  required String label,
  String? hint,
  String? prefix,
  String? suffix,
  Widget? suffixIcon,
}) {
  final scheme = Theme.of(context).colorScheme;
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w),
      );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixText: prefix,
    suffixText: suffix,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: scheme.surface,
    border: border(scheme.outlineVariant),
    enabledBorder: border(scheme.outlineVariant),
    focusedBorder: border(scheme.primary, 2),
    errorBorder: border(scheme.error),
    focusedErrorBorder: border(scheme.error, 2),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  );
}

ButtonStyle bigButton({
  Color? background,
  Color? foreground,
  EdgeInsetsGeometry? padding,
}) {
  return FilledButton.styleFrom(
    backgroundColor: background,
    foregroundColor: foreground,
    padding: padding,
    minimumSize: const Size.fromHeight(52),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
  );
}

ButtonStyle outlinedBig({EdgeInsetsGeometry? padding}) {
  return OutlinedButton.styleFrom(
    padding: padding,
    minimumSize: const Size.fromHeight(52),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
  );
}

class StatusStyle {
  const StatusStyle(this.color, this.icon, this.title);
  final Color color;
  final IconData icon;
  final String title;
}

StatusStyle statusStyle(BuildContext context, ServiceStatus status) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return switch (status) {
    ServiceStatus.ok => StatusStyle(
        dark ? const Color(0xFF2DD4BF) : const Color(0xFF0F9D8A),
        Icons.check_circle_outline,
        'Servis masih aman'),
    ServiceStatus.soon => StatusStyle(
        dark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
        Icons.schedule,
        'Servis segera'),
    ServiceStatus.overdue => StatusStyle(
        dark ? const Color(0xFFFF6B6B) : const Color(0xFFDC3E3E),
        Icons.warning_amber_rounded,
        'Servis terlambat'),
    ServiceStatus.unknown => StatusStyle(
        dark ? const Color(0xFFAAB6C2) : const Color(0xFF64707D),
        Icons.help_outline,
        'Belum ada jadwal'),
  };
}
