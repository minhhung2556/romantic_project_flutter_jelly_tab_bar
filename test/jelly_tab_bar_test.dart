import 'package:flutter_jelly_tab_bar/flutter_jelly_tab_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _icons = [Icons.home, Icons.search, Icons.favorite, Icons.person];

Widget _app(Widget child) => MaterialApp(
  home: Scaffold(
    body: Align(alignment: Alignment.bottomCenter, child: child),
  ),
);

Widget _bar({
  TabController? controller,
  List<IconData> icons = _icons,
  Duration duration = const Duration(milliseconds: 400),
  Color activeColor = const Color(0xff83181D),
  EdgeInsets margin = EdgeInsets.zero,
  double height = 72,
  Color iconColor = Colors.white,
}) => JellyTabBar(
  controller: controller,
  duration: duration,
  activeColor: activeColor,
  margin: margin,
  height: height,
  iconColor: iconColor,
  tabs: [for (final i in icons) Icon(i)],
);

Color? _background(WidgetTester tester, int index) {
  final button = tester.widget<ElevatedButton>(
    find.byType(ElevatedButton).at(index),
  );
  return button.style!.backgroundColor!.resolve({});
}

void main() {
  group('render', () {
    testWidgets('shows one button and icon per tab', (tester) async {
      await tester.pumpWidget(_app(_bar()));
      await tester.pumpAndSettle();
      expect(find.byType(ElevatedButton), findsNWidgets(_icons.length));
      for (final icon in _icons) {
        expect(find.byIcon(icon), findsOneWidget);
      }
    });

    testWidgets('applies height and margin', (tester) async {
      await tester.pumpWidget(
        _app(_bar(height: 80, margin: const EdgeInsets.all(16))),
      );
      await tester.pumpAndSettle();
      final size = tester.getSize(find.byType(JellyTabBar));
      expect(size.height, 80 + 32);
    });

    testWidgets('applies iconColor to the icons', (tester) async {
      await tester.pumpWidget(_app(_bar(iconColor: Colors.amber)));
      await tester.pumpAndSettle();
      final button = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton).first,
      );
      expect(button.style!.foregroundColor!.resolve({}), Colors.amber);
    });

    testWidgets('selects the first tab initially', (tester) async {
      await tester.pumpWidget(_app(_bar()));
      await tester.pumpAndSettle();
      expect(_background(tester, 0), const Color(0xff83181D));
      for (var i = 1; i < _icons.length; i++) {
        expect(_background(tester, i), Colors.transparent);
      }
    });

    testWidgets('supports duplicate icons', (tester) async {
      await tester.pumpWidget(
        _app(_bar(icons: const [Icons.home, Icons.home, Icons.home])),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ElevatedButton).at(2));
      await tester.pumpAndSettle();
      expect(_background(tester, 0), Colors.transparent);
      expect(_background(tester, 1), Colors.transparent);
      expect(_background(tester, 2), const Color(0xff83181D));
    });

    testWidgets('uses the custom activeColor', (tester) async {
      await tester.pumpWidget(_app(_bar(activeColor: Colors.blue)));
      await tester.pumpAndSettle();
      expect(_background(tester, 0), Colors.blue);
    });
  });

  group('selection', () {
    testWidgets('tapping a tab selects it and clears the previous one', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_bar()));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.favorite));
      await tester.pumpAndSettle();
      expect(_background(tester, 2), const Color(0xff83181D));
      expect(_background(tester, 0), Colors.transparent);
    });

    testWidgets('updates an external TabController', (tester) async {
      const tickers = TestVSync();
      final controller = TabController(length: _icons.length, vsync: tickers);
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(_bar(controller: controller)));
      await tester.pumpAndSettle();
      expect(controller.index, 0);
      await tester.tap(find.byIcon(Icons.person));
      await tester.pumpAndSettle();
      expect(controller.index, 3);
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      expect(controller.index, 1);
    });

    testWidgets('does not dispose an external TabController', (tester) async {
      const tickers = TestVSync();
      final controller = TabController(length: _icons.length, vsync: tickers);
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(_bar(controller: controller)));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_app(const SizedBox()));
      expect(() => controller.index = 1, returnsNormally);
    });
  });

  group('animation', () {
    testWidgets('runs for the duration and then settles', (tester) async {
      await tester.pumpWidget(_app(_bar()));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.search));
      await tester.pump();
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('moves the selected tab while animating', (tester) async {
      await tester.pumpWidget(_app(_bar(duration: const Duration(seconds: 1))));
      await tester.pumpAndSettle();
      final settledTop = tester.getTopLeft(find.byIcon(Icons.search)).dy;
      await tester.tap(find.byIcon(Icons.search));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final movingTop = tester.getTopLeft(find.byIcon(Icons.search)).dy;
      expect(movingTop, isNot(settledTop));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byIcon(Icons.search)).dy, settledTop);
    });

    testWidgets('paints a custom background', (tester) async {
      await tester.pumpWidget(_app(_bar()));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(JellyTabBar),
          matching: find.byType(CustomPaint),
        ),
        findsWidgets,
      );
    });
  });

  group('updates', () {
    testWidgets('keeps the selection when only duration changes', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_bar()));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.favorite));
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _app(_bar(duration: const Duration(milliseconds: 800))),
      );
      await tester.pumpAndSettle();
      expect(_background(tester, 2), const Color(0xff83181D));
    });

    testWidgets('rebuilding with an equal tab count keeps the selection', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_bar()));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.person));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_app(_bar()));
      await tester.pumpAndSettle();
      expect(_background(tester, 3), const Color(0xff83181D));
    });

    testWidgets('changing the tab count rebuilds the buttons', (tester) async {
      await tester.pumpWidget(_app(_bar()));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.person));
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _app(_bar(icons: const [Icons.home, Icons.search])),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ElevatedButton), findsNWidgets(2));
      expect(_background(tester, 1), const Color(0xff83181D));
    });
  });
}
