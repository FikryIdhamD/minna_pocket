import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minna_pocket/shared/theme/app_theme.dart';
import 'package:minna_pocket/shared/utils/strings.dart';
import 'package:minna_pocket/shared/widgets/book_image.dart';

class _DiskAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = await File(key).readAsBytes();
    return ByteData.sublistView(bytes);
  }
}

void main() {
  testWidgets(
      'BookImage membatasi ukuran gambar kecil dan membuka zoom dialog saat diketuk',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: DefaultAssetBundle(
          bundle: _DiskAssetBundle(),
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(
              body: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BookImage('img/L01/rc1.webp'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Gambar 320x311 dengan scale 1.5 tidak membengkak memenuhi tinggi layar.
    final imgSize = tester.getSize(find.byType(Image));
    expect(imgSize.width, lessThan(250));
    expect(imgSize.height, lessThanOrEqualTo(240));

    // Ketuk gambar -> muncul dialog dengan InteractiveViewer (zoom in / zoom out).
    await tester.tap(find.byType(BookImage));
    await tester.pumpAndSettle();

    final viewerFinder = find.byType(InteractiveViewer);
    expect(viewerFinder, findsOneWidget);
    final viewer = tester.widget<InteractiveViewer>(viewerFinder);
    expect(viewer.maxScale, greaterThanOrEqualTo(3.0));
    expect(viewer.minScale, lessThanOrEqualTo(1.0));

    // Ketuk dua kali untuk zoom in, lalu ketuk dua kali lagi untuk reset.
    final center = tester.getCenter(viewerFinder);
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(center);
    await tester.pumpAndSettle();
    expect(viewer.transformationController!.value.getMaxScaleOnAxis(),
        greaterThan(2.0));

    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(center);
    await tester.pumpAndSettle();
    expect(viewer.transformationController!.value.getMaxScaleOnAxis(),
        closeTo(1.0, 0.01));

    // Tombol tutup menutup dialog.
    await tester.tap(find.byTooltip(S.close));
    await tester.pumpAndSettle();
    expect(viewerFinder, findsNothing);
  });
}
