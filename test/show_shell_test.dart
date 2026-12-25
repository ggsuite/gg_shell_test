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
  const garden = TestGarden();

  group('showShell(tester, module)', () {
    for (final (name, size) in [
      ('phone', TestScreen.phone),
      ('phonePortrait', TestScreen.phonePortrait),
      ('tablet', TestScreen.tablet),
      ('tabletPortrait', TestScreen.tabletPortrait),
    ]) {
      testShell('fills the screen $name', (tester) async {
        await showShell(tester, garden, size: size, at: '/beds');
        expect(tester.getSize(find.byType(ShellApp)), size);
        expect(find.shellNode('/beds/water'), findsOneWidget);
      });
    }

    testShell('shows the module on a phone by default', (tester) async {
      final runtime = await showShell(tester, garden);
      expect(tester.getSize(find.byType(ShellApp)), TestScreen.phone);
      expect(find.text('Welcome'), findsOneWidget);
      expect(runtime.tree.key, 'garden');
    });

    testShell('opens a place, also a dialog', (tester) async {
      await showShell(tester, garden, at: '/beds/info');
      expect(find.text('Info text'), findsOneWidget);
    });

    testShell('fails when there is no such place', (tester) async {
      expect(
        await errorOf(() => showShell(tester, garden, at: '/pond')),
        'Cannot open "/pond": There is no such place.',
      );
    });

    testShell('speaks the language of the user', (tester) async {
      await showShell(tester, garden, languages: ['de'], at: '/beds');
      expect(find.text('Beete'), findsOneWidget);

      // Another shell in the same test starts anew
      await showShell(
        tester,
        garden,
        languages: ['es'],
        texts: const ShellTexts({
          'es': {ShellText.undo: 'Deshacer'},
        }),
        at: '/beds',
      );
      expect(find.text('Beds'), findsOneWidget);
      expect(find.bySemanticsLabel('Deshacer'), findsOneWidget);
    });

    testShell('takes inputs instead of those of the module', (tester) async {
      Object? well(ShellRuntime runtime) =>
          UiValue(runtime.tree.childByPath('/tapList/well')).value;

      expect(well(await showShell(tester, garden, at: '/beds')), isFalse);

      final input = taps(isOpen: true);
      final runtime = await showShell(
        tester,
        garden,
        inputs: {'taps': input},
        at: '/beds',
      );
      expect(well(runtime), isTrue);
      expect(UiValue(input.childByPath('/well')).owner, same(input));

      // The module works as before
      await tester.tapNode('/tapList/well');
      expect(well(runtime), isFalse);
      await tester.tapNode('/beds/dry');
      expect(runtime.tree.get<int>('/beds/#values/water'), 0);
      expect(runtime, hasNoUiErrors(look: const TestLook()));
    });

    testShell('puts a widget around the shell', (tester) async {
      await showShell(
        tester,
        garden,
        wrap: (shell) => KeyedSubtree(key: const Key('around'), child: shell),
      );
      expect(
        find.ancestor(
          of: find.byType(ShellApp),
          matching: find.byKey(const Key('around')),
        ),
        findsOneWidget,
      );
    });
  });
}
