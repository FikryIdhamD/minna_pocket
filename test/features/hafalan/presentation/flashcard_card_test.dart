import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minna_pocket/features/hafalan/domain/providers/deck_providers.dart';
import 'package:minna_pocket/features/hafalan/presentation/widgets/flashcard_card.dart';
import 'package:minna_pocket/shared/theme/app_theme.dart';
import 'package:minna_pocket/shared/utils/srs.dart';
import 'package:minna_pocket/shared/utils/strings.dart';

void main() {
  testWidgets(
      'FlashcardCard membalik kartu saat diketuk dan memanggil navigasi Sebelumnya/Berikutnya',
      (tester) async {
    var flipped = false;
    var index = 1;
    SrsGrade? lastGrade;
    const card = DeckCard(
      key: 'kanji:中国人',
      front: '中国人',
      reading: 'ちゅうごくじん',
      romaji: 'chuugokujin',
      meaning: 'orang Tiongkok',
      lessons: [1],
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => FlashcardCard(
                card: card,
                cardIndex: index,
                isKanji: true,
                flipped: flipped,
                slideDirection: 1,
                onToggleFlip: () => setState(() => flipped = !flipped),
                onGrade: (g) => lastGrade = g,
                onPrev: index > 0 ? () => setState(() => index--) : null,
                onNext: () => setState(() => index++),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('中国人'), findsOneWidget);
    expect(find.text('Ketuk kartu untuk melihat jawaban'), findsOneWidget);

    await tester.tap(find.text('中国人'));
    await tester.pumpAndSettle();

    expect(find.text('ちゅうごくじん'), findsOneWidget);
    expect(find.text(S.gradeBisa), findsOneWidget);

    await tester.tap(find.text(S.gradeBisa));
    expect(lastGrade, SrsGrade.bisa);

    await tester.tap(find.text(S.prev));
    await tester.pumpAndSettle();
    expect(index, 0);

    await tester.tap(find.text(S.next));
    await tester.pumpAndSettle();
    expect(index, 1);
  });
}
