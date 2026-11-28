import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kalamna/main.dart';

void main() {
  testWidgets(
    'KalamnaApp Phase 0 shell enforces RTL in Arabic and LTR in English',
    (WidgetTester tester) async {
      await tester.pumpWidget(const KalamnaApp(autoBootstrap: false));
      await tester.pumpAndSettle();

      expect(find.text('كلامنا | KALAMNA'), findsOneWidget);
      expect(find.text('كلامنا.. لغتنا تجمعنا.'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(Scaffold))),
        TextDirection.rtl,
      );
      expect(find.byIcon(Icons.arrow_forward_rounded), findsNWidgets(6));

      // تبديل اللغتين
      await tester.tap(find.byIcon(Icons.swap_horiz_rounded));
      await tester.pumpAndSettle();

      // التبديل إلى الإنجليزية (LTR)
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(find.text('KALAMNA | كلامنا'), findsOneWidget);
      expect(find.text('KALAMNA.. Our language unites us.'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(Scaffold))),
        TextDirection.ltr,
      );

      // التبديل إلى الوضع الداكن
      await tester.tap(find.byIcon(Icons.dark_mode_outlined));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    },
  );

  testWidgets('Meets accessibility guidelines in light and dark modes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KalamnaApp(autoBootstrap: false));
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));

    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });
}
