import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/core/theme/bluty_theme.dart';
import 'package:bluty/core/widgets/action_tile.dart';
import 'package:bluty/core/widgets/info_banner.dart';
import 'package:bluty/core/widgets/status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: BlutyTheme.light(),
    home: Scaffold(body: child),
  ),
);

Color? _boxColor(WidgetTester tester, Finder of) =>
    (tester
                .widget<Container>(
                  find.ancestor(of: of, matching: find.byType(Container)).first,
                )
                .decoration
            as BoxDecoration?)
        ?.color;

void main() {
  group('InfoBanner', () {
    testWidgets('shows its message on the tone colour', (tester) async {
      await _pump(
        tester,
        const InfoBanner(tone: BannerTone.warning, message: 'Data expires'),
      );

      expect(find.text('Data expires'), findsOneWidget);
      expect(
        _boxColor(tester, find.text('Data expires')),
        BlutyColors.light.warningSoft,
      );
    });
  });

  group('ActionTile', () {
    testWidgets('shows its texts and reacts to a tap', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        ActionTile(
          icon: Icons.apartment_outlined,
          title: 'My unit',
          subtitle: 'Users and access log',
          onTap: () => taps++,
        ),
      );

      expect(find.text('Users and access log'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
      await tester.tap(find.text('My unit'));
      expect(taps, 1);
    });

    testWidgets('has no chevron when it does nothing', (tester) async {
      await _pump(
        tester,
        const ActionTile(icon: Icons.apartment_outlined, title: 'Apto 301'),
      );

      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
    });
  });

  group('StatusChip', () {
    testWidgets('shows its label on the tone colour', (tester) async {
      await _pump(
        tester,
        const StatusChip(label: 'Suspended', tone: ChipTone.warning),
      );

      expect(find.text('Suspended'), findsOneWidget);
      expect(
        _boxColor(tester, find.text('Suspended')),
        BlutyColors.light.warningSoft,
      );
    });
  });
}
