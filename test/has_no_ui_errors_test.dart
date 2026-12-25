// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter_test/flutter_test.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_shell_test/gg_shell_test.dart';
import 'package:gg_tree/gg_tree.dart';

import 'garden.dart';

/// A look that forgot how to draw a toggle
class _LookWithoutToggle extends TestLook {
  const _LookWithoutToggle();

  @override
  Map<String, ControlBuilder> get controls =>
      {...super.controls}..remove(UiControl.toggle);
}

void main() {
  ShellRuntime garden([List<Tree<Json>> broken = const []]) {
    final runtime = ShellRuntime(TestGarden(broken: broken));
    addTearDown(runtime.dispose);
    return runtime;
  }

  String mismatch(Object? item, Matcher matcher) {
    expect(matcher.matches(item, {}), isFalse);
    return '${matcher.describeMismatch(item, StringDescription(), {}, false)}';
  }

  group('hasNoUiErrors()', () {
    testShell('matches a garden without mistakes', (_) async {
      expect(garden(), hasNoUiErrors());
      expect(garden(), hasNoUiErrors(look: const TestLook()));
      expect(garden(), hasNoUiErrors(languages: ['en', 'de']));
    });

    testShell('names every mistake', (_) async {
      final runtime = garden([
        Ui.trigger('fly', label: 'Fly', action: 'fly'),
        Ui.element('stone', label: text('Stone')),
      ]);
      expect(
        mismatch(
          runtime,
          hasNoUiErrors(
            look: const _LookWithoutToggle(),
            languages: ['en', 'de'],
          ),
        ),
        'has these mistakes:\n'
        '  - /beds/fly: there is no action "fly"\n'
        '  - a translation is missing: /beds/stone#label: de\n'
        '  - /beds/mulch: nothing draws a "toggle"\n'
        '  - /tapList/well: nothing draws a "toggle"',
      );
    });

    testShell('asks for a look and languages only if they are given', (
      _,
    ) async {
      expect(
        garden([Ui.element('stone', label: text('Stone'))]),
        hasNoUiErrors(),
      );
    });

    test('describes itself', () {
      expect(
        '${hasNoUiErrors().describe(StringDescription())}',
        'a shell without mistakes in its UI tree',
      );
      expect(mismatch('garden', hasNoUiErrors()), 'is no ShellRuntime');
    });
  });
}
