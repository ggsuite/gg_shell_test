<!--
@license
Copyright (c) ggsuite

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# gg_shell_test

[![pub package](https://img.shields.io/pub/v/gg_shell_test.svg)](https://pub.dev/packages/gg_shell_test)

Test helpers for apps on [gg_shell](https://pub.dev/packages/gg_shell): a shell
around one module, screen sizes, finders and gestures by node path, the
semantics as text.

## Motivation

A module of an app describes its places and controls in a tree, and a shell
shows them. A test of the module needs a shell too, and every package that has
one wrote the same helpers again: start a shell, set the size of the screen,
wait, tap.

This package has them once. A test names a control by its path in the tree, so
it holds whatever the look draws and whatever language is shown.

## Installation

```bash
flutter pub add dev:gg_shell_test
```

## Usage

```dart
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
```

### Show a module

`showShell` starts a shell with the module alone, waits until it has settled and
returns its `ShellRuntime`. `testShell` is a `testWidgets` that leaves no timer
of the shell behind.

```dart
final runtime = await showShell(
  tester,
  const GardenModule(),
  size: TestScreen.tabletPortrait,
  at: '/bed',
  languages: ['de'],
  look: const MyLook(),
);
```

- `inputs` replaces what the module creates as its own inputs, by name
- `texts` adds a language to what the shell says itself
- `wrap` puts a widget around the shell, e.g. a `DefaultAssetBundle`

### Find and touch

```dart
await tester.tapNode('/bed/water');
await tester.dragNode('/bed/height', const Offset(60, 0));
await tester.enterTextAt('/bed/name', 'South');
await tester.tapAndSettle(find.shellAction('undo'));

expect(find.shellNode('/bed/water'), findsOneWidget);
expect(find.shellIcon('undo2'), findsOneWidget);
```

### Check the tree

```dart
expect(runtime, hasNoUiErrors(look: const MyLook(), languages: ['en', 'de']));
```

The test fails with a list of all mistakes: unknown actions, missing
translations, controls the look cannot draw.

### Read the semantics

`semanticsText` returns what a screen reader finds, one line for each node:
`label = value (hint) [states] <actions>`.

```dart
final text = await semanticsText(tester, of: find.shellNode('/bed/water'));
expect(text, 'Water: 30 <tap>');
```

## Limitations

- `TestLook`, the default look, is there for tests of what an app does. It draws
  neither the search nor the help nor a question. Hand in the look of a product
  to test how it looks
- Everything waits with `pumpAndSettle`. A module that never stops moving needs
  `pumpWidget` and `pump`
- `tapNode` taps the center. Find the parts of a control, such as the options of
  a choice, with `find.descendant`
- A page that draws itself has no `ElementControl`. Put a `HelpTarget` with the
  node around what is to be found
- `semanticsText` returns a text and writes no files

## Documentation

- [API reference](https://pub.dev/documentation/gg_shell_test/latest/)
- [Changelog](CHANGELOG.md)

## Status

New. The API is used by few apps so far. Breaking changes come with a new major
version.

## License

MIT — see [LICENSE](LICENSE).
