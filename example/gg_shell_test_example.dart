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

/// The app to be tested: a page with the water of a garden bed
class GardenModule extends AppModule {
  const GardenModule();

  @override
  String get key => 'garden';

  @override
  Tree<Json> buildUiTree() => Ui.app(
    key,
    label: 'Garden',
    children: [
      Ui.page(
        'bed',
        label: 'Bed',
        undo: true,
        values: {'water': 30},
        rents: rent(toolbar: ['undo']),
        children: [
          Ui.number(
            'water',
            label: 'Water',
            value: '#water',
            min: 0,
            max: 100,
            step: 10,
          ),
        ],
      ),
    ],
  );
}

void main() {
  testShell('a tap adds water, and undo takes it back', (tester) async {
    final runtime = await showShell(tester, const GardenModule(), at: '/bed');
    int water() => runtime.tree.get<int>('/bed/#values/water');

    await tester.tapNode('/bed/water');
    expect(water(), 40);

    await tester.tapAndSettle(find.shellAction('undo'));
    expect(water(), 30);
  });

  testShell('the bed has no mistakes and can be read aloud', (tester) async {
    final runtime = await showShell(tester, const GardenModule(), at: '/bed');
    expect(runtime, hasNoUiErrors(look: const TestLook()));
    expect(await semanticsText(tester), '''
Bed
Undo [button, disabled] <tap>
Water: 30 <tap>''');
  });
}
