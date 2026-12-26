import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../services/progress_service/domain/providers/user_data_provider.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/theme/text_theme.dart';
import '../../../../shared/utils/srs.dart';
import '../../../../shared/utils/strings.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/async_view.dart';
import '../../domain/providers/deck_providers.dart';
import '../widgets/flashcard_card.dart';

String deckTitle(String deck) {
  if (deck == 'hira') return 'Hiragana';
  if (deck == 'kata') return 'Katakana';
  if (deck.startsWith('kanji-')) return 'Kanji Bab ${deck.substring(6)}';
  return 'Kartu';
}

class FlashcardScreen extends ConsumerStatefulWidget {
  const FlashcardScreen({super.key, required this.deck});

  final String deck;

  @override
  ConsumerState<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends ConsumerState<FlashcardScreen> {
  List<DeckCard>? _cards;
  int _index = 0;
  int _maxIndex = 0;
  int _direction = 1;
  bool _flipped = false;
  final Set<int> _graded = {};

  void _init(List<DeckCard> source) {
    _cards ??= List<DeckCard>.from(source);
  }

  void _shuffle() {
    if (_cards == null) return;
    setState(() {
      _cards = List<DeckCard>.from(_cards!)..shuffle(Random());
      _index = 0;
      _maxIndex = 0;
      _direction = 1;
      _flipped = false;
      _graded.clear();
    });
  }

  void _grade(DeckCard card, SrsGrade grade) {
    ref.read(userDataProvider.notifier).srsReview(card.key, grade);
    setState(() {
      _graded.add(_index);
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

  void _restart(List<DeckCard> source) {
    setState(() {
      _cards = List<DeckCard>.from(source);
      _index = 0;
      _maxIndex = 0;
      _direction = 1;
      _flipped = false;
      _graded.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final deckAsync = ref.watch(deckProvider(widget.deck));
    final title = deckTitle(widget.deck);

    return deckAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const SkeletonList(),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ErrorView(
          message: S.loadError,
          onRetry: () => ref.invalidate(deckProvider(widget.deck)),
        ),
      ),
      data: (source) {
        if (source.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(title)),
            body: Center(
              child: Text('Tidak ada kartu.', style: AppText.body),
            ),
          );
        }
        _init(source);
        final cards = _cards!;
        final done = _index >= cards.length;

        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            actions: [
              if (!done)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(right: Sp.x2),
                    child: Text(
                      '${_index + 1} / ${cards.length}',
                      style: AppText.bodySm.copyWith(color: p.inkMuted),
                    ),
                  ),
                ),
              IconButton(
                tooltip: S.shuffle,
                onPressed: _shuffle,
                icon: AppIcon(AppIcons.shuffle, color: p.ink),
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
                      ? _doneView(source, p)
                      : FlashcardCard(
                          card: cards[_index],
                          cardIndex: _index,
                          isKanji: widget.deck.startsWith('kanji-'),
                          flipped: _flipped,
                          slideDirection: _direction,
                          onToggleFlip: () =>
                              setState(() => _flipped = !_flipped),
                          onGrade: (g) => _grade(cards[_index], g),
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

  Widget _doneView(List<DeckCard> source, AppPalette p) {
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
          onPressed: () => _restart(source),
          child: const Text('Ulangi'),
        ),
        const SizedBox(height: Sp.x2),
        OutlinedButton(
          onPressed: () => context.pop(),
          child: const Text('Kembali'),
        ),
      ],
    );
  }
}
