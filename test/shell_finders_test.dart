// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter_test/flutter_test.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_test/gg_shell_test.dart';

import 'garden.dart';

void main() {
  Future<void> show(WidgetTester tester) =>
      showShell(tester, const TestGarden(), at: '/beds');

  group('ShellFinders', () {
    testShell('shellNode(path) finds the outermost widget of a node', (
      tester,
    ) async {
      await show(tester);
      for (final path in ['/beds/water', '/beds/dry', '/tapList/well']) {
        expect(find.shellNode(path), findsOneWidget, reason: path);
        expect(tester.widget(find.shellNode(path)), isA<ElementControl>());
      }

      // A page is no control. The look has put a help target around it.
      expect(tester.widget(find.shellNode('/beds/info')), isA<HelpTarget>());
    });

    testShell('shellNode(path) finds nothing that is not shown', (
      tester,
    ) async {
      await show(tester);
      expect(find.shellNode('/beds/info/text'), findsNothing);
      expect(find.shellNode('/beds/wat'), findsNothing);
      expect(
        find.shellNode('/beds/wat').toString(),
        contains('node "/beds/wat" of the UI tree'),
      );
    });

    testShell('shellAction(id) and shellIcon(id) find a button', (
      tester,
    ) async {
      await show(tester);
      expect(find.shellAction('undo'), findsOneWidget);
      expect(
        find.descendant(
          of: find.shellAction('undo'),
          matching: find.shellIcon('undo2'),
        ),
        findsOneWidget,
      );

      // The trigger of the page is a button, too
      expect(find.shellAction('dry'), findsOneWidget);
      expect(find.shellAction('fly'), findsNothing);
      expect(find.shellIcon('fly'), findsNothing);
    });
  });
}
