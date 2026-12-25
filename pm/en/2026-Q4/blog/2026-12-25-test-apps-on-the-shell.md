<!--
@license
Copyright (c) ggsuite

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# Test apps on the shell

## Motivation

- A module of an app draws nothing itself. To test it, a shell has to run around
  it, on a screen of a given size, with a look
- Each package with a module wrote the same helpers for that. A package cannot
  import the `test` folder of another one, so they were copied
- Tests that look for a text on the screen break with the next wording or the
  next look, although the module works

## Strategy

- Put into one package what all copies had in common, and nothing that belongs to
  one product
- Name controls by their path in the UI tree. The path is what a module
  promises, the text is not
- Bring a plain look, so that a test of the logic needs neither a product nor
  its fonts

## A shell around one module

```dart
testShell('a tap adds water', (tester) async {
  final runtime = await showShell(tester, const GardenModule(), at: '/bed');
  await tester.tapNode('/bed/water');
  expect(runtime.tree.get<int>('/bed/#values/water'), 40);
});
```

- `showShell` sets the size, starts the shell, opens the place and waits. A place
  that does not exist fails the test at once, instead of showing the start page
- `testShell` waits at the end for the timers of the supply chain
- `inputs` replaces what the module creates for itself when it runs alone. The
  paths stay as they are, since no host is put around it

## Finders and gestures

- `find.shellNode`, `find.shellAction` and `find.shellIcon` are extensions of
  `find`, and the gestures are extensions of the tester. So they do not collide
  with the helpers a test file has already
- A control has two widgets for its node, one within the other. The finder takes
  the outer one
- A gesture at a path nobody shows names that path

## A list of mistakes

- `hasNoUiErrors` runs the check of the UI tree with the actions and the kinds of
  controls the module brings
- With a look it also names icons and controls nobody draws, with languages the
  missing translations
- All mistakes are listed at once

## The semantics as text

```text
Bed
Undo [button, disabled] <tap>
Water: 30 <tap>
```

- `semanticsText` reads the screen in the order a screen reader does. The result
  is short enough to stand in a test
- States and actions have words of this package. A new flag in Flutter does not
  change them
- It returns a text. Whether it goes into a file is up to the test

## Open Points

- `TestLook` draws neither the search nor the help nor a question. The shell of
  the runtime answers for them
- There is no size for a desktop yet
- `gg_shell` cannot use these helpers in its own tests: this package builds on
  it
