// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter_test/flutter_test.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_shell_test/gg_shell_test.dart';

import 'garden.dart';

void main() {
  late ShellRuntime runtime;

  Future<void> show(WidgetTester tester) async =>
      runtime = await showShell(tester, const TestGarden(), at: '/beds');

  Object? valueOf(String key) =>
      UiValue(runtime.tree.childByPath('/beds/$key')).value;

  group('ShellGestures', () {
    testShell('tapAndSettle(finder) and tapNode(path) tap', (tester) async {
      await show(tester);
      await tester.tapNode('/beds/water');
      expect(valueOf('water'), 40);
      await tester.tapAndSettle(find.shellAction('undo'));
      expect(valueOf('water'), 30);
    });

    testShell('dragNode(path, offset) drags', (tester) async {
      await show(tester);
      await tester.dragNode('/beds/height', const Offset(60, 0));
      expect(valueOf('height'), greaterThan(30));
    });

    testShell('enterTextAt(path, text) replaces the text', (tester) async {
      await show(tester);
      await tester.enterTextAt('/beds/name', 'North');
      expect(valueOf('name'), 'North');
    });

    testShell('name the path when nobody shows it', (tester) async {
      await show(tester);
      for (final gesture in [
        () => tester.tapNode('/beds/pond'),
        () => tester.dragNode('/beds/pond', const Offset(9, 0)),
        () => tester.enterTextAt('/beds/pond', 'x'),
      ]) {
        expect(await errorOf(gesture), contains('node "/beds/pond"'));
      }
    });
  });
}
