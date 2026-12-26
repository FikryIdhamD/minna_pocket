// @reusable ui: Kartu surface berbingkai, daftar bersekat, kotak info tanpa kunci, dan tombol opsi kuis.

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/text_theme.dart';
import '../utils/strings.dart';
import 'app_icon.dart';

/// Kartu berlatar `surface` dengan border dan sudut `Radii.lgAll`.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.clipBehavior = Clip.antiAlias,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: Radii.lgAll,
        border: Border.all(color: p.border),
      ),
      clipBehavior: clipBehavior,
      child: child,
    );
  }
}

/// Kartu berbingkai yang otomatis menyisipkan `Divider` antar baris.
class DividedCard extends StatelessWidget {
  const DividedCard({super.key, required this.children, this.margin});

  final List<Widget> children;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SurfaceCard(
      margin: margin,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: p.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Kotak info standar untuk bagian latihan tanpa kunci jawaban (Renshuu B & Mondai).
class NoKeyInfoBox extends StatelessWidget {
  const NoKeyInfoBox({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(Sp.x3),
      decoration: BoxDecoration(
        borderRadius: Radii.mdAll,
        border: Border.all(color: p.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIcon(AppIcons.info, size: 18, color: p.inkMuted),
          const SizedBox(width: Sp.x2),
          Expanded(
            child: Text(
              S.noKeyMondai,
              style: AppText.bodySm.copyWith(color: p.inkMuted),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol pilihan jawaban kuis (4 opsi) dengan status benar/salah setelah dijawab.
class QuizOptionButton extends StatelessWidget {
  const QuizOptionButton({
    super.key,
    required this.label,
    required this.answered,
    required this.isCorrect,
    required this.isSelected,
    this.onTap,
    this.textAlign = TextAlign.start,
  });

  final String label;
  final bool answered;
  final bool isCorrect;
  final bool isSelected;
  final VoidCallback? onTap;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Color? bg;
    Color? border;
    Color? fg;
    if (answered) {
      if (isCorrect) {
        bg = p.successSubtle;
        border = p.success;
        fg = p.success;
      } else if (isSelected) {
        bg = p.dangerSubtle;
        border = p.danger;
        fg = p.danger;
      }
    }

    return OutlinedButton(
      onPressed: answered ? null : onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg ?? p.ink,
        disabledForegroundColor: fg ?? p.inkMuted,
        side: BorderSide(
          color: border ?? p.border,
          width: border != null ? 1.8 : 1,
        ),
        padding: const EdgeInsets.symmetric(vertical: Sp.x3, horizontal: Sp.x4),
      ),
      child: Text(label, textAlign: textAlign, style: AppText.bodyStrong),
    );
  }
}
