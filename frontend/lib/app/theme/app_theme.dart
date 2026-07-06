import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 修仙风设计系统
/// 与产品计划书 §8 视觉风格对齐：墨夜底色 + 金线描边 + 紫气/灵气青点缀
class AppTheme {
  AppTheme._();

  // ===== 色板 =====
  // 背景层
  static const Color bgDarkest = Color(0xFF0A0814); // 深夜墨色
  static const Color bgDark = Color(0xFF130F26); // 主背景
  static const Color bgDarkElevated = Color(0xFF1C1733); // 卡片/抬升
  static const Color bgDarkCard = Color(0xFF221C3A); // 卡片内部

  // 主色：金线
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFF4D77A);
  static const Color goldDark = Color(0xFF8C7426);

  // 辅色
  static const Color purpleQi = Color(0xFF7C4DFF); // 紫气
  static const Color purpleDeep = Color(0xFF4A148C);
  static const Color cyanQi = Color(0xFF4DD0E1); // 灵气青
  static const Color redPill = Color(0xFFE57373); // 丹火
  static const Color jadeGreen = Color(0xFF66BB6A); // 玉翠

  // 文字
  static const Color textPrimary = Color(0xFFF5F5F7);
  static const Color textSecondary = Color(0xFFB0AFC4);
  static const Color textHint = Color(0xFF6C6893);
  static const Color textDisabled = Color(0xFF45415F);

  // 状态
  static const Color success = Color(0xFF66BB6A);
  static const Color warning = Color(0xFFFFB74D);
  static const Color error = Color(0xFFE57373);

  // 分隔
  static const Color divider = Color(0xFF2A2440);
  static const Color border = Color(0xFF3A3358);

  // ===== 渐变 =====
  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF130F26), Color(0xFF0A0814)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFD4AF37), Color(0xFFF4D77A)],
  );

  static const LinearGradient purpleGoldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7C4DFF), Color(0xFFD4AF37)],
  );

  /// 主修仙风主题（暗色）
  static ThemeData get cultivation {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      fontFamily: 'PingFang SC',
    );

    final colorScheme = ColorScheme.fromSeed(
      seedColor: purpleQi,
      primary: gold,
      secondary: purpleQi,
      brightness: Brightness.dark,
    );

    return base.copyWith(
      colorScheme: colorScheme,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: textPrimary,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          fontFamily: 'PingFang SC',
        ),
        iconTheme: IconThemeData(color: gold),
      ),
      cardTheme: CardThemeData(
        color: bgDarkElevated,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgDarkCard,
        hintStyle: const TextStyle(color: textHint),
        labelStyle: const TextStyle(color: textSecondary),
        floatingLabelStyle: const TextStyle(color: gold),
        prefixIconColor: textSecondary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: gold, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: bgDarkest,
          disabledBackgroundColor: goldDark,
          disabledForegroundColor: textHint,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: goldLight,
          textStyle: const TextStyle(fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: gold,
          side: const BorderSide(color: gold),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      iconTheme: const IconThemeData(color: textPrimary),
      dividerTheme: const DividerThemeData(color: divider, thickness: 1, space: 1),
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: textPrimary, fontSize: 32, fontWeight: FontWeight.bold),
        displayMedium: TextStyle(color: textPrimary, fontSize: 28, fontWeight: FontWeight.bold),
        headlineMedium: TextStyle(color: textPrimary, fontSize: 22, fontWeight: FontWeight.w600),
        titleLarge: TextStyle(color: textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: textPrimary, fontSize: 16),
        bodyMedium: TextStyle(color: textSecondary, fontSize: 14),
        bodySmall: TextStyle(color: textHint, fontSize: 12),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: bgDarkElevated,
        contentTextStyle: const TextStyle(color: textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: gold,
        linearTrackColor: Color(0xFF2A2440),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: gold,
        foregroundColor: bgDarkest,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  // 兼容旧引用
  static ThemeData get light => cultivation;
}

/// 境界配色（与产品计划书 §1 等级体系对齐）
class RealmPalette {
  final String label;
  final Color primary;
  final Color accent;
  final LinearGradient gradient;

  const RealmPalette._(this.label, this.primary, this.accent, this.gradient);

  static final Map<String, RealmPalette> _byFirstChar = {
    '练': const RealmPalette._('练气', Color(0xFF4DD0E1), Color(0xFF26C6DA),
        LinearGradient(colors: [Color(0xFF4DD0E1), Color(0xFF26A69A)])),
    '筑': const RealmPalette._('筑基', Color(0xFF66BB6A), Color(0xFF43A047),
        LinearGradient(colors: [Color(0xFF66BB6A), Color(0xFF2E7D32)])),
    '结': const RealmPalette._('结丹', Color(0xFFFFB74D), Color(0xFFFB8C00),
        LinearGradient(colors: [Color(0xFFFFB74D), Color(0xFFE65100)])),
    '元': const RealmPalette._('元婴', Color(0xFFAB47BC), Color(0xFF7B1FA2),
        LinearGradient(colors: [Color(0xFFAB47BC), Color(0xFF4A148C)])),
    '化': const RealmPalette._('化神', Color(0xFF5C6BC0), Color(0xFF3949AB),
        LinearGradient(colors: [Color(0xFF5C6BC0), Color(0xFF1A237E)])),
    '炼': const RealmPalette._('炼虚', Color(0xFF26A69A), Color(0xFF00897B),
        LinearGradient(colors: [Color(0xFF26A69A), Color(0xFF004D40)])),
    '合': const RealmPalette._('合体', Color(0xFFD4AF37), Color(0xFFFFD700),
        LinearGradient(colors: [Color(0xFFD4AF37), Color(0xFF8C7426)])),
  };

  static RealmPalette fromName(String realmName) {
    if (realmName.isEmpty) return _byFirstChar['练']!;
    return _byFirstChar[realmName[0]] ?? _byFirstChar['练']!;
  }
}
