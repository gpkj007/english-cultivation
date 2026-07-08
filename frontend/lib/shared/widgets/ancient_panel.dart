import 'package:flutter/material.dart';
import '../../core/theme/ancient_theme.dart';

class AncientPanel extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;
  final double width;
  final double height;

  const AncientPanel({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.width = 1100,
    this.height = 650,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AncientColors.panelBg,
          border: Border.all(color: AncientColors.woodBorder, width: 8),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.8), blurRadius: 50, offset: const Offset(0, 20)),
            BoxShadow(color: AncientColors.woodBorder.withValues(alpha: 0.3), blurRadius: 40, offset: Offset.zero),
          ],
        ),
        child: Column(
          children: [
            _header(),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AncientColors.headerTop, AncientColors.headerBottom],
        ),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Row(
        children: [
          if (actions != null) Row(mainAxisSize: MainAxisSize.min, children: actions!),
          const Spacer(),
          Text(title, style: AncientStyles.titleText),
          const Spacer(),
          if (actions != null) const SizedBox(width: 80),
        ],
      ),
    );
  }
}

class AncientSubPanel extends StatelessWidget {
  final String? title;
  final Widget child;
  final EdgeInsets padding;

  const AncientSubPanel({
    super.key,
    this.title,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AncientColors.subPanelBg,
        border: Border.all(color: AncientColors.subBorder),
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(color: AncientColors.subBorder.withValues(alpha: 0.3), blurRadius: 15, offset: Offset.zero),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                color: AncientColors.subTitleBg,
                border: Border(bottom: BorderSide(color: AncientColors.subBorder)),
              ),
              child: Text(title!, textAlign: TextAlign.center, style: AncientStyles.subtitleText),
            ),
          Expanded(child: Padding(padding: padding, child: child)),
        ],
      ),
    );
  }
}

class AncientBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  const AncientBtn({super.key, required this.label, this.onPressed, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: GestureDetector(
        onTap: loading ? null : onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AncientColors.btnTop, AncientColors.btnBottom],
            ),
            border: Border.all(color: AncientColors.woodBorder),
            borderRadius: BorderRadius.circular(4),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 6, offset: const Offset(0, 3))],
          ),
          child: Center(
            child: loading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
}

class AncientInput extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;

  const AncientInput({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AncientColors.inputBg,
        border: Border.all(color: AncientColors.subBorder),
        borderRadius: BorderRadius.circular(4),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: AncientStyles.inputText,
        cursorColor: AncientColors.textDark,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: AncientColors.textMuted, fontSize: 14),
          floatingLabelStyle: const TextStyle(color: AncientColors.woodLight, fontSize: 12),
          prefixIcon: Icon(icon, color: AncientColors.woodLight),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          filled: true,
          fillColor: AncientColors.inputBg,
        ),
      ),
    );
  }
}

class AncientAttrItem extends StatelessWidget {
  final String label;
  final String value;
  final bool power;

  const AncientAttrItem({super.key, required this.label, required this.value, this.power = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: AncientColors.subTitleBg.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(4),
        border: const Border(left: BorderSide(color: AncientColors.leftBorder, width: 4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AncientStyles.attrLabel),
          Text(value, style: power ? AncientStyles.attrValuePower : AncientStyles.attrValue),
        ],
      ),
    );
  }
}

class AncientAvatar extends StatelessWidget {
  final String emoji;
  final double size;

  const AncientAvatar({super.key, this.emoji = '🥻', this.size = 140});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AncientColors.imgBorder,
        shape: BoxShape.circle,
        border: Border.all(color: AncientColors.woodBorder, width: 2),
      ),
      child: Center(child: Text(emoji, style: TextStyle(fontSize: size * 0.5))),
    );
  }
}
