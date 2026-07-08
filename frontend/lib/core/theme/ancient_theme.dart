import 'package:flutter/material.dart';

class AncientColors {
  static const bgDark = Color(0xFF2C1A11);
  static const bgRadial1 = Color(0xFF4A3121);
  static const bgRadial2 = Color(0xFF1A0F0A);
  static const panelBg = Color(0xFFF4ECD8);
  static const panelBg75 = Color(0xBFFFF4EC);
  static const headerTop = Color(0xFF5C3A21);
  static const headerBottom = Color(0xFF3D2414);
  static const gold = Color(0xFFF7D070);
  static const woodBorder = Color(0xFF5C3A21);
  static const woodLight = Color(0xFF7A4F31);
  static const subPanelBg = Color(0xBFFFFBF0);
  static const subBorder = Color(0xFFD2B48C);
  static const subTitleBg = Color(0xFFE6D3B3);
  static const textDark = Color(0xFF3D2414);
  static const textBrown = Color(0xFF4A2E1B);
  static const textMuted = Color(0xFF7A6249);
  static const leftBorder = Color(0xFF8B4513);
  static const accentRed = Color(0xFFB22222);
  static const accentOrange = Color(0xFFD47A00);
  static const btnTop = Color(0xFFA0522D);
  static const btnBottom = Color(0xFF8B4513);
  static const inputBg = Color(0xFFFDF8EE);
  static const imgBorder = Color(0xFFB8966C);
  static const leftColumnBg = Color(0xFFE2D1B6);
}

class AncientStyles {
  static const titleText = TextStyle(
    fontFamily: 'SimSun',
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AncientColors.gold,
    letterSpacing: 6,
  );

  static const subtitleText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: AncientColors.textDark,
    letterSpacing: 2,
  );

  static const attrLabel = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: AncientColors.textDark,
  );

  static const attrValue = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.bold,
    color: AncientColors.accentRed,
  );

  static const attrValuePower = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: AncientColors.accentOrange,
  );

  static const bodyText = TextStyle(
    fontSize: 13,
    color: AncientColors.textBrown,
  );

  static const mutedText = TextStyle(
    fontSize: 12,
    color: AncientColors.textMuted,
  );

  static const inputText = TextStyle(
    fontSize: 15,
    color: AncientColors.textDark,
  );
}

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
