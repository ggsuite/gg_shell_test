// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_tree/gg_tree.dart';

/// A garden with every kind of control, a dialog and one input
/// - [broken] More elements of the page, e.g. ones with a mistake
class TestGarden extends AppModule {
  const TestGarden({this.broken = const []});

  final List<Tree<Json>> broken;

  @override
  String get key => 'garden';

  @override
  Tree<Json> buildUiTree() => Ui.app(
    key,
    label: text('Garden', de: 'Garten'),
    view: 'start',
    rents: rent(toolbarGlobal: ['tips']),
    children: [
      Ui.page(
        'beds',
        label: text('Beds', de: 'Beete'),
        undo: true,
        values: {'water': 30, 'name': 'South', 'soil': 'sand', 'height': 0},
        rents: rent(toolbar: ['undo', 'redo']),
        elementsFrom: const ['>taps'],
        children: [
          Ui.number(
            'water',
            label: text('Water', de: 'Wasser'),
            value: '#water',
            min: 0,
            max: 50,
            step: 10,
            unit: 'l',
          ),
          Ui.number('rows', label: 'Rows', value: '#rows', min: 1, max: 2),
          Ui.toggle('mulch', label: 'Mulch', value: '#mulch'),
          Ui.textField('name', label: 'Name', value: '#name'),
          Ui.choice(
            'soil',
            label: 'Soil',
            value: '#soil',
            options: const [
              UiOption('sand', label: 'Sand'),
              UiOption('clay', label: 'Clay'),
            ],
          ),
          Ui.control(
            'height',
            kind: 'height',
            label: 'Height',
            value: '#height',
          ),
          Ui.trigger('dry', label: 'Dry out', action: 'dry'),
          Ui.element('note', label: 'A note'),
          Ui.dialog(
            'info',
            label: 'Info',
            children: [Ui.element('text', label: 'Info text')],
          ),
          ...broken,
        ],
      ),
    ],
  );

  @override
  Map<String, PlaceBuilder> get views => {
    'start': (_, _) => const Center(child: Text('Welcome')),
  };

  @override
  Map<String, ShellAction> get actions => {
    'dry': ShellAction(
      icon: 'garden.sun',
      label: 'Dry',
      blockedBy: (c) =>
          c.place.get<int>('#values/water') == 0 ? 'It is dry already' : null,
      run: (c) => c.shell.edit(() => c.place.set('./#values/water', 0)),
    ),
    'tips': ShellAction(icon: 'garden.sun', label: 'Tips', run: (_) {}),
  };

  @override
  Map<String, ShellIconBuilder> get icons => {
    'garden.sun': (_, size, _) => SizedBox.square(dimension: size),
  };

  /// A kind of its own, which follows a horizontal drag
  @override
  Map<String, ControlKind> get controls => {
    'height': ControlKind(
      check: (_, value) => value is int,
      builder: (_, control) => GestureDetector(
        onHorizontalDragUpdate: (details) => control.set(
          (control.value! as int) + details.delta.dx.round(),
          gesture: this,
        ),
        child: Text('Height: ${control.value}'),
      ),
    ),
  };

  @override
  Map<String, Tree<Json>> createInputs() => {'taps': taps(isOpen: false)};
}

/// The input of the garden: water taps
Tree<Json> taps({required bool isOpen}) => Ui.data(
  'tapList',
  values: {'well': isOpen},
  children: [Ui.toggle('well', label: 'Well', value: '#well')],
);

/// Returns what [run] throws, as a text. Matchers for futures cannot be used:
/// Flutter allows only one of its functions to run at a time.
Future<String?> errorOf(Future<void> Function() run) async {
  try {
    await run();
  } catch (e) {
    return '$e';
  }
  return null;
}
