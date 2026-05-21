import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_theme.dart';

// ─── Sheet Handle ─────────────────────────────────────────────────────────────
/// The small grey pill shown at the top of every modal bottom sheet.
class SheetHandle extends StatelessWidget {
  final Color? color;
  const SheetHandle({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final sub = AppTheme.of(context).sub;
    return Center(
      child: Container(
        width: 36, height: 4,
        decoration: BoxDecoration(
          color: (color ?? sub).withOpacity(0.3),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

// ─── Error Row ────────────────────────────────────────────────────────────────
/// Icon + text error hint used under form fields.
class ErrorRow extends StatelessWidget {
  final String text;
  const ErrorRow({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 14),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text,
                style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

// ─── Field Label ──────────────────────────────────────────────────────────────
/// Small uppercase-ish label above an input field.
class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final sub = AppTheme.of(context).sub;
    return Text(text,
        style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: sub,
            letterSpacing: 0.3));
  }
}

// ─── App Input Field ──────────────────────────────────────────────────────────
/// Animated, focus-aware text field used by Login, AddIMEI sheet, and Redeem.
class AppInputField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData prefixIcon;
  final bool obscure;
  final Widget? suffix;
  final TextInputType keyboardType;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final void Function(String)? onChanged;
  final Color? accentColor;
  final bool hasError;

  const AppInputField({
    super.key,
    required this.controller,
    required this.hint,
    required this.prefixIcon,
    this.obscure = false,
    this.suffix,
    this.keyboardType = TextInputType.text,
    this.maxLength,
    this.inputFormatters,
    this.onChanged,
    this.accentColor,
    this.hasError = false,
  });

  @override
  State<AppInputField> createState() => _AppInputFieldState();
}

class _AppInputFieldState extends State<AppInputField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final t       = AppTheme.of(context);
    final accent  = widget.accentColor ?? AppColors.cyan;
    final borderC = widget.hasError
        ? Colors.redAccent
        : (_focused ? accent : t.borderColor);

    return Focus(
      onFocusChange: (f) => setState(() => _focused = f),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: t.inputFill,
          borderRadius: AppRadius.bsm,
          border: Border.all(
            color: borderC,
            width: _focused || widget.hasError ? 1.5 : 1,
          ),
        ),
        child: TextField(
          controller: widget.controller,
          obscureText: widget.obscure,
          keyboardType: widget.keyboardType,
          maxLength: widget.maxLength,
          inputFormatters: widget.inputFormatters,
          onChanged: widget.onChanged,
          style: TextStyle(
              fontSize: 14, color: t.fg, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(color: t.sub, fontSize: 14),
            prefixIcon:
                Icon(widget.prefixIcon, color: _focused ? accent : t.sub, size: 18),
            suffixIcon: widget.suffix,
            border: InputBorder.none,
            counterText: '',
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }
}

// ─── Primary Button ───────────────────────────────────────────────────────────
/// Full-width gradient/solid call-to-action button.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final Color? color;
  final Color? colorEnd; // if set, uses a gradient

  const PrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.loading = false,
    this.color,
    this.colorEnd,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.cyan;
    return GestureDetector(
      onTap: (loading || onTap == null) ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          gradient: colorEnd != null
              ? LinearGradient(
                  colors: [c, colorEnd!],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : null,
          color: colorEnd == null ? (loading ? c.withOpacity(0.7) : c) : null,
          borderRadius: AppRadius.bsm,
          boxShadow: [
            BoxShadow(
              color: c.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: loading
              ? const SizedBox(
                  width: 20, height: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
              : Text(
                  label,
                  style: GoogleFonts.dmSans(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3),
                ),
        ),
      ),
    );
  }
}

// ─── Outline Button ───────────────────────────────────────────────────────────
/// Full-width outlined secondary button (e.g. "Scan barcode").
class OutlineButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  const OutlineButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.cyan;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: c.withOpacity(0.08),
          borderRadius: AppRadius.bsm,
          border: Border.all(color: c.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: c, size: 18),
            const SizedBox(width: 8),
            Text(label,
                style: TextStyle(
                    color: c, fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

// ─── Section Header ───────────────────────────────────────────────────────────
/// "Title  ·  See all" row used in Home and IMEIs tab.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? trailing;
  final VoidCallback? onTrailingTap;

  const SectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onTrailingTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = AppTheme.of(context).fg;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: GoogleFonts.dmSans(
                fontSize: 15, fontWeight: FontWeight.w700, color: fg)),
        if (trailing != null)
          GestureDetector(
            onTap: onTrailingTap,
            child: Text(trailing!,
                style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.cyan,
                    fontWeight: FontWeight.w500)),
          ),
      ],
    );
  }
}