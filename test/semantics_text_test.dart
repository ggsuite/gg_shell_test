// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:ui' show Tristate;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_shell_test/gg_shell_test.dart';

import 'garden.dart';

/// What a screen reader finds on the page with the beds
const _beds = '''
Back [button] <tap>
Beds
Undo [button, disabled] <tap>
Redo [button, disabled] <tap>
Tips [button] <tap>
Water: 30 l <tap>
Rows: - <tap>
Mulch: off <tap>
Name = South [text field]
Soil:
● Sand <tap>
○ Clay <tap>
Height: 0
Dry out [button] <tap>
A note
Well: off <tap>
> Info <tap>''';

void main() {
  /// Shows some widgets below each other
  Future<void> show(WidgetTester tester, List<Widget> widgets) =>
      tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(children: widgets),
        ),
      );

  group('semanticsText(tester)', () {
    testShell('reads a page of a shell', (tester) async {
      await showShell(tester, const TestGarden(), at: '/beds');
      expect(await semanticsText(tester), _beds);

      // Reading changes nothing
      expect(await semanticsText(tester), _beds);
    });

    testShell('reads only a part of it', (tester) async {
      await showShell(tester, const TestGarden(), at: '/beds');
      Future<String> at(Finder finder) => semanticsText(tester, of: finder);

      expect(await at(find.shellNode('/beds/water')), 'Water: 30 l <tap>');
      expect(
        await at(find.shellAction('undo')),
        'Undo [button, disabled] <tap>',
      );
      expect(
        await errorOf(() => at(find.shellNode('/beds/pond'))),
        contains('/beds/pond'),
      );
    });

    testWidgets('switches the semantics on itself', (tester) async {
      await show(tester, const [Text('A'), Text('B')]);
      expect(tester.binding.semanticsEnabled, isFalse);
      expect(await semanticsText(tester), 'A\nB');
      expect(tester.binding.semanticsEnabled, isFalse);
    }, semanticsEnabled: false);

    testWidgets('writes label, value, hint, states and actions', (
      tester,
    ) async {
      void act() {}
      await show(tester, [
        Semantics(
          container: true,
          label: 'Water\nin liters',
          value: '30',
          increasedValue: '40',
          decreasedValue: '20',
          hint: 'Swipe up',
          slider: true,
          onIncrease: act,
          onDecrease: act,
          child: const SizedBox(width: 9, height: 9),
        ),
        for (final semantics in [
          (String label, Widget child) => Semantics(
            container: true,
            label: label,
            link: true,
            header: true,
            image: true,
            checked: true,
            selected: true,
            expanded: true,
            onLongPress: act,
            onDismiss: act,
            child: child,
          ),
          (String label, Widget child) => Semantics(
            container: true,
            label: label,
            button: true,
            checked: false,
            selected: false,
            enabled: false,
            expanded: false,
            child: child,
          ),
          (String label, Widget child) => Semantics(
            container: true,
            label: label,
            toggled: true,
            enabled: true,
            textField: true,
            readOnly: true,
            child: child,
          ),
          (String label, Widget child) => Semantics(
            container: true,
            label: label,
            mixed: true,
            child: child,
          ),
          (String label, Widget child) => Semantics(
            container: true,
            label: label,
            toggled: false,
            child: child,
          ),
        ].indexed)
          semantics.$2(
            'Node ${semantics.$1}',
            const SizedBox(width: 9, height: 9),
          ),
      ]);
      expect((await semanticsText(tester)).split('\n'), [
        'Water / in liters = 30 (Swipe up) [slider] <increase, decrease>',
        'Node 0 [link, header, image, checked, selected, expanded] '
            '<long press, dismiss>',
        'Node 1 [button, unchecked, disabled, collapsed]',
        'Node 2 [text field, on, read only]',
        'Node 3 [partly checked]',
        'Node 4 [off]',
      ]);
    });

    testWidgets('leaves out what says nothing', (tester) async {
      await show(tester, [
        Semantics(
          container: true,
          enabled: true,
          child: const SizedBox(width: 9, height: 9),
        ),
        const Text('A'),
      ]);
      final nodes = tester.semantics.simulatedAccessibilityTraversal();
      expect(
        nodes.first.getSemanticsData().flagsCollection.isEnabled,
        Tristate.isTrue,
      );
      expect(await semanticsText(tester), 'A');
    });

    testWidgets('a merged widget has nothing of its own', (tester) async {
      await show(tester, [
        MergeSemantics(
          child: Semantics(button: true, child: const Text('Open')),
        ),
      ]);
      expect(await semanticsText(tester), 'Open [button]');
      expect(await semanticsText(tester, of: find.text('Open')), '');
    });
  });
}
