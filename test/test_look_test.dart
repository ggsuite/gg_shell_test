// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_shell_test/gg_shell_test.dart';

import 'garden.dart';

void main() {
  late ShellRuntime runtime;

  Future<void> show(WidgetTester tester, [String at = '/beds']) async =>
      runtime = await showShell(tester, const TestGarden(), at: at);

  Object? valueOf(String key) =>
      UiValue(runtime.tree.childByPath('/beds/$key')).value;

  /// What is written at a node
  String textAt(WidgetTester tester, String path) => tester
      .widget<Text>(
        find
            .descendant(of: find.shellNode(path), matching: find.byType(Text))
            .first,
      )
      .data!;

  group('TestLook', () {
    testShell('draws all controls and icons of the shell', (tester) async {
      await show(tester);
      expect(missingInLook(runtime, const TestLook()), isEmpty);
      expect(find.textContaining('⚠'), findsNothing);
      expect(
        const TestLook().controls.keys,
        containsAll([...uiControlChecks.keys, UiControl.label]),
      );
    });

    testShell('a tap on a number adds a step, up to the largest', (
      tester,
    ) async {
      await show(tester);
      expect(textAt(tester, '/beds/water'), 'Water: 30 l');
      for (final expected in [40, 50, 0]) {
        await tester.tapNode('/beds/water');
        expect(valueOf('water'), expected);
      }
      expect(textAt(tester, '/beds/water'), 'Water: 0 l');
    });

    testShell('a number without a value starts at the smallest', (
      tester,
    ) async {
      await show(tester);
      expect(textAt(tester, '/beds/rows'), 'Rows: -');
      await tester.tapNode('/beds/rows');
      expect(textAt(tester, '/beds/rows'), 'Rows: 1');
    });

    testShell('a tap on a toggle switches it', (tester) async {
      await show(tester);
      for (final (expected, text) in [(true, 'on'), (false, 'off')]) {
        await tester.tapNode('/beds/mulch');
        expect(valueOf('mulch'), expected);
        expect(textAt(tester, '/beds/mulch'), 'Mulch: $text');
      }
    });

    testShell('a tap on an option chooses it', (tester) async {
      await show(tester);
      expect(find.text('● Sand'), findsOneWidget);
      await tester.tapAndSettle(find.text('○ Clay'));
      expect(valueOf('soil'), 'clay');
      expect(find.text('● Clay'), findsOneWidget);
      expect(find.text('○ Sand'), findsOneWidget);
    });

    testShell('a text is typed, and follows undo', (tester) async {
      await show(tester);
      String shown() => tester
          .widget<EditableText>(find.byType(EditableText))
          .controller
          .text;

      expect(shown(), 'South');
      await tester.enterTextAt('/beds/name', 'Ea');
      await tester.enterTextAt('/beds/name', 'East');
      expect(valueOf('name'), 'East');

      // What was typed in one go is undone together
      await tester.tapAndSettle(find.shellAction('undo'));
      expect(valueOf('name'), 'South');
      expect(shown(), 'South');
    });

    testShell('a trigger runs its action', (tester) async {
      await show(tester);
      await tester.tapNode('/beds/dry');
      expect(valueOf('water'), 0);
    });

    testShell('pages are opened by lines, and left by the corner', (
      tester,
    ) async {
      await show(tester);
      expect(find.text('Beds'), findsOneWidget);
      await tester.tapNode('/beds/info');
      expect(find.text('Info text'), findsOneWidget);
      await tester.tapAndSettle(find.shellAction('flow.cancel'));
      expect(find.text('Info text'), findsNothing);
      await tester.tapAndSettle(find.shellAction('nav.up'));
      expect(find.text('Welcome'), findsOneWidget);
    });
  });
}
