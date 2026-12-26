import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../services/progress_service/domain/providers/user_data_provider.dart';
import '../../../../shared/domain/providers/settings_provider.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/theme/text_theme.dart';
import '../../../../shared/utils/srs.dart';
import '../../../../shared/utils/strings.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../domain/providers/review_queue.dart';
import '../widgets/flashcard_card.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  List<ReviewQueueItem>? _queue;
  int _index = 0;
  int _maxIndex = 0;
  int _direction = 1;
  bool _flipped = false;
  final Set<int> _graded = {};

  void _init(List<ReviewQueueItem> source) {
    _queue ??= List<ReviewQueueItem>.from(source);
  }

  Future<void> _grade(ReviewQueueItem item, SrsGrade grade) async {
    final firstTime = _graded.add(_index);
    if (item.isNew && firstTime) {
      await recordNewCardIntroduced(ref.read(sharedPreferencesProvider));
    }
    ref.read(userDataProvider.notifier).srsReview(item.card.key, grade);
    if (!mounted) return;
    setState(() {
      if (grade == SrsGrade.lupa && firstTime) {
        _queue!.add(ReviewQueueItem(card: item.card, isNew: false));
      }
      _direction = 1;
      _index++;
      _maxIndex = max(_maxIndex, _index);
      _flipped = false;
    });
  }

  void _prev() {
    if (_index <= 0) return;
    setState(() {
      _direction = -1;
      _index--;
      _flipped = false;
    });
  }

  void _next() {
    if (_index >= _maxIndex) return;
    setState(() {
      _direction = 1;
      _index++;
      _flipped = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final queueAsync = ref.watch(reviewQueueProvider);

    return queueAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text(S.reviewToday)),
        body: const SkeletonList(),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text(S.reviewToday)),
        body: ErrorView(
          message: S.loadError,
          onRetry: () => ref.invalidate(reviewQueueProvider),
        ),
      ),
      data: (source) {
        _init(source);
        final queue = _queue!;
        if (queue.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text(S.reviewToday)),
            body: SafeArea(
              top: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(Sp.screen),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppIcon(AppIcons.checkCircle, size: 48, color: p.success),
                      const SizedBox(height: Sp.x3),
                      Text(
                        'Semua kartu sudah diulas hari ini.',
                        textAlign: TextAlign.center,
                        style: AppText.title,
                      ),
                      const SizedBox(height: Sp.x5),
                      FilledButton(
                        onPressed: () => context.pop(),
                        child: const Text('Kembali'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        final done = _index >= queue.length;

        return Scaffold(
          appBar: AppBar(
            title: const Text(S.reviewToday),
            actions: [
              if (!done)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(right: Sp.screen),
                    child: Text(
                      '${_index + 1} / ${queue.length}',
                      style: AppText.bodySm.copyWith(color: p.inkMuted),
                    ),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: Sizes.maxContentWidth),
                child: Padding(
                  padding: const EdgeInsets.all(Sp.screen),
                  child: done
                      ? _doneView(p)
                      : FlashcardCard(
                          card: queue[_index].card,
                          cardIndex: _index,
                          isKanji: queue[_index].card.key.startsWith('kanji:'),
                          flipped: _flipped,
                          slideDirection: _direction,
                          onToggleFlip: () =>
                              setState(() => _flipped = !_flipped),
                          onGrade: (g) => _grade(queue[_index], g),
                          onPrev: _index > 0 ? _prev : null,
                          onNext: _index < _maxIndex ? _next : null,
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _doneView(AppPalette p) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppIcon(AppIcons.checkCircle, size: 48, color: p.success),
        const SizedBox(height: Sp.x3),
        Text(
          'Selesai! ${_graded.length} kartu diulas.',
          textAlign: TextAlign.center,
          style: AppText.title,
        ),
        const SizedBox(height: Sp.x5),
        FilledButton(
          onPressed: () => context.pop(),
          child: const Text('Kembali'),
        ),
      ],
    );
  }
}
