import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/tts_service/domain/providers/tts_service.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/theme/text_theme.dart';
import '../../../../shared/utils/srs.dart';
import '../../../../shared/utils/strings.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../domain/providers/deck_providers.dart';

/// @reusable ui: Kartu flashcard 3D flip + transisi geser antar kartu dengan navigasi sebelumnya/berikutnya (dipakai FlashcardScreen & ReviewScreen).
class FlashcardCard extends ConsumerWidget {
  const FlashcardCard({
    super.key,
    required this.card,
    required this.cardIndex,
    required this.isKanji,
    required this.flipped,
    required this.slideDirection,
    required this.onToggleFlip,
    required this.onGrade,
    this.onPrev,
    this.onNext,
  });

  final DeckCard card;
  final int cardIndex;
  final bool isKanji;
  final bool flipped;
  final int slideDirection; // 1 = maju, -1 = mundur ke kartu sebelumnya
  final VoidCallback onToggleFlip;
  final ValueChanged<SrsGrade> onGrade;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final cardHeight = MediaQuery.sizeOf(context).height * 0.46;
    final cardKey = ValueKey('${card.key}_$cardIndex');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        GestureDetector(
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            if (v > 250 && onPrev != null) onPrev!();
            if (v < -250 && onNext != null) onNext!();
          },
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, anim) {
              final incoming = child.key == cardKey;
              final begin = Offset(
                (incoming ? 0.25 : -0.25) * slideDirection,
                0,
              );
              return FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: begin,
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              );
            },
            child: TweenAnimationBuilder<double>(
              key: cardKey,
              tween: Tween<double>(begin: 0, end: flipped ? 1 : 0),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              builder: (context, t, _) {
                final showBack = t > 0.5;
                final angle = showBack ? (t - 1.0) * pi : t * pi;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0012)
                    ..rotateY(angle),
                  child: Material(
                    color: p.surface,
                    borderRadius: Radii.lgAll,
                    child: InkWell(
                      borderRadius: Radii.lgAll,
                      onTap: onToggleFlip,
                      child: Container(
                        height: cardHeight,
                        padding: const EdgeInsets.all(Sp.x5),
                        decoration: BoxDecoration(
                          borderRadius: Radii.lgAll,
                          border: Border.all(color: p.border),
                        ),
                        child: showBack ? _back(ref, p) : _front(p),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: Sp.x4),
        if (flipped)
          Row(
            children: [
              _gradeBtn(S.gradeLupa, p.danger, () => onGrade(SrsGrade.lupa)),
              const SizedBox(width: Sp.x2),
              _gradeBtn(S.gradeSusah, p.ink, () => onGrade(SrsGrade.susah)),
              const SizedBox(width: Sp.x2),
              _gradeBtn(S.gradeBisa, p.ink, () => onGrade(SrsGrade.bisa)),
              const SizedBox(width: Sp.x2),
              _gradeBtn(S.gradeMudah, p.success, () => onGrade(SrsGrade.mudah)),
            ],
          )
        else
          SizedBox(
            height: 48,
            child: Center(
              child: Text(
                'Ketuk kartu untuk melihat jawaban',
                style: AppText.bodySm.copyWith(color: p.inkMuted),
              ),
            ),
          ),
        const SizedBox(height: Sp.x2),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              onPressed: onPrev,
              icon: AppIcon(
                AppIcons.chevronLeft,
                size: 18,
                color: onPrev != null ? p.primaryStrong : p.inkSubtle,
              ),
              label: const Text(S.prev),
            ),
            TextButton.icon(
              onPressed: onNext,
              iconAlignment: IconAlignment.end,
              icon: AppIcon(
                AppIcons.chevronRight,
                size: 18,
                color: onNext != null ? p.primaryStrong : p.inkSubtle,
              ),
              label: const Text(S.next),
            ),
          ],
        ),
        const Spacer(),
      ],
    );
  }

  Widget _front(AppPalette p) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          card.front,
          style: AppText.brushCard.copyWith(color: p.ink),
        ),
      ),
    );
  }

  Widget _back(WidgetRef ref, AppPalette p) {
    final ttsText =
        isKanji ? (card.reading?.split('・').first ?? card.front) : card.front;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (!isKanji) ...[
          Text(card.romaji ?? '', style: AppText.title),
          const SizedBox(height: Sp.x3),
          IconButton.filledTonal(
            tooltip: S.speak,
            style: IconButton.styleFrom(backgroundColor: p.primarySubtle),
            onPressed: () => ref.read(ttsServiceProvider).speak(ttsText),
            icon: AppIcon(AppIcons.speaker, color: p.primary),
          ),
        ] else ...[
          Text(
            card.reading ?? '',
            textAlign: TextAlign.center,
            style: AppText.jpTitle(1).copyWith(color: p.ink),
          ),
          const SizedBox(height: Sp.x1),
          Text(
            card.romaji ?? '',
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: p.inkMuted),
          ),
          const SizedBox(height: Sp.x3),
          Text(
            card.meaning ?? '—',
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: p.secondary),
          ),
          if (card.lessons.isNotEmpty) ...[
            const SizedBox(height: Sp.x3),
            Text(
              'Muncul di: Bab ${card.lessons.join(', ')}',
              style: AppText.caption.copyWith(color: p.inkMuted),
            ),
          ],
          const SizedBox(height: Sp.x3),
          IconButton.filledTonal(
            tooltip: S.speak,
            style: IconButton.styleFrom(backgroundColor: p.primarySubtle),
            onPressed: () => ref.read(ttsServiceProvider).speak(ttsText),
            icon: AppIcon(AppIcons.speaker, color: p.primary),
          ),
        ],
      ],
    );
  }

  Widget _gradeBtn(String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: Sp.x3),
        ),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
