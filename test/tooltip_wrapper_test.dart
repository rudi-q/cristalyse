import 'package:cristalyse/cristalyse.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _point = DataPointInfo(
  data: {'x': 1, 'y': 2},
  screenPosition: Offset(50, 50),
  dataIndex: 0,
);

Widget _materialWrapper(BuildContext context, Widget child) =>
    Material(type: MaterialType.transparency, child: child);

/// Pumps a [ChartTooltipOverlay] and shows a tooltip for [_point].
Future<void> _showTooltip(WidgetTester tester, TooltipConfig config) async {
  late BuildContext innerContext;
  await tester.pumpWidget(
    MaterialApp(
      home: ChartTooltipOverlay(
        config: config,
        child: Builder(
          builder: (context) {
            innerContext = context;
            return const SizedBox.expand();
          },
        ),
      ),
    ),
  );

  ChartTooltipProvider.of(
    innerContext,
    listen: false,
  )!
      .showTooltip(_point, const Offset(50, 50));
  await tester.pumpAndSettle();
}

void main() {
  group('TooltipConfig.wrapper', () {
    testWidgets('tooltips have no Material ancestor without a wrapper', (
      WidgetTester tester,
    ) async {
      await _showTooltip(
        tester,
        TooltipConfig(
          builder: (_) => const ListTile(title: Text('Revenue')),
          showDelay: Duration.zero,
        ),
      );

      final error = tester.takeException();
      expect(error, isA<FlutterError>());
      expect(error.toString(), contains('No Material widget found'));
    });

    testWidgets('wrapper can provide a Material ancestor', (
      WidgetTester tester,
    ) async {
      await _showTooltip(
        tester,
        TooltipConfig(
          builder: (_) => const ListTile(title: Text('Revenue')),
          showDelay: Duration.zero,
          wrapper: _materialWrapper,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Revenue'), findsOneWidget);
      expect(
        find.ancestor(
            of: find.text('Revenue'), matching: find.byType(Material)),
        findsWidgets,
      );
    });

    testWidgets('wrapper wraps the styled tooltip container', (
      WidgetTester tester,
    ) async {
      const wrapperKey = Key('tooltip-wrapper');
      await _showTooltip(
        tester,
        TooltipConfig(
          builder: (_) => const Text('Revenue'),
          showDelay: Duration.zero,
          backgroundColor: const Color(0xFF123456),
          wrapper: (context, child) =>
              KeyedSubtree(key: wrapperKey, child: child),
        ),
      );

      // The background container sits inside the wrapper, matching where the
      // Material wrapper used to be before 1.18.0.
      final container = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color ==
                const Color(0xFF123456),
      );
      expect(container, findsOneWidget);
      expect(
        find.descendant(of: find.byKey(wrapperKey), matching: container),
        findsOneWidget,
      );
    });

    test('copyWith keeps the wrapper unless replaced', () {
      final config = TooltipConfig(wrapper: _materialWrapper);

      expect(
        config.copyWith(builder: (_) => const Text('a')).wrapper,
        same(_materialWrapper),
      );

      Widget other(BuildContext context, Widget child) => child;
      expect(config.copyWith(wrapper: other).wrapper, same(other));
    });

    test('chart.tooltip() keeps the wrapper from the given config', () {
      Widget builder(DataPointInfo point) => const Text('a');
      final chart = CristalyseChart()
        ..tooltip(builder, config: TooltipConfig(wrapper: _materialWrapper));

      final built = chart.build() as AnimatedCristalyseChartWidget;
      expect(built.interaction.tooltip?.wrapper, same(_materialWrapper));
      expect(built.interaction.tooltip?.builder, same(builder));
    });

    test('wrapper defaults to null', () {
      expect(const TooltipConfig().wrapper, isNull);
      expect(TooltipConfig.defaultConfig.wrapper, isNull);
    });
  });
}
