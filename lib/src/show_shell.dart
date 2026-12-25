// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_json/gg_json.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';
import 'package:gg_tree/gg_tree.dart';

import 'test_look.dart';

// #############################################################################
/// Sizes of screens, in logical pixels
abstract final class TestScreen {
  /// A phone in landscape
  static const Size phone = Size(844, 390);

  /// A phone in portrait
  static const Size phonePortrait = Size(390, 844);

  /// A tablet in landscape
  static const Size tablet = Size(1210, 834);

  /// A tablet in portrait
  static const Size tabletPortrait = Size(834, 1210);
}

// .............................................................................
/// Shows [module] alone in a shell, waits until everything has settled, and
/// returns the runtime.
///
/// The size of the screen and the runtime are cleaned up when the test ends.
/// Use it within `testShell`, which leaves no timer behind.
///
/// - [look] How the shell looks. A product hands in its own one.
/// - [size] The size of the screen, e.g. one of [TestScreen]
/// - [at] The place that is opened, as a path or link. The test fails if there
///   is no such place.
/// - [languages] The languages of the user, the preferred one first
/// - [texts] What the shell says itself, for languages the host adds
/// - [inputs] Replace what the module creates as its own inputs, by their
///   names. All paths stay as they are.
/// - [wrap] Puts a widget around the shell, e.g. a `DefaultAssetBundle`
Future<ShellRuntime> showShell(
  WidgetTester tester,
  AppModule module, {
  ShellLook look = const TestLook(),
  Size size = TestScreen.phone,
  String at = '/',
  List<String> languages = const ['en'],
  ShellTexts texts = const ShellTexts(),
  Map<String, Tree<Json>> inputs = const {},
  Widget Function(Widget shell)? wrap,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final runtime = ShellRuntime(
    inputs.isEmpty ? module : _ModuleWithInputs(module, inputs),
    languages: languages,
    texts: texts,
  );
  addTearDown(runtime.dispose);

  // Another shell of the same test must not take over the state of this one
  final app = ShellApp(key: UniqueKey(), runtime: runtime, look: look);
  await tester.pumpWidget(wrap?.call(app) ?? app);

  final result = runtime.shell.navigate(at);
  if (!result.isOk) {
    fail('Cannot open "$at": ${runtime.shell.textOf(result.reason)}');
  }
  await tester.pumpAndSettle();
  return runtime;
}

// #############################################################################
/// Hands everything on to [module], except for the inputs a test gives
class _ModuleWithInputs extends AppModule {
  const _ModuleWithInputs(this.module, this.inputs);

  final AppModule module;
  final Map<String, Tree<Json>> inputs;

  @override
  String get key => module.key;

  @override
  Tree<Json> buildUiTree() => module.buildUiTree();

  @override
  Map<String, PlaceBuilder> get views => module.views;

  @override
  Map<String, ShellAction> get actions => module.actions;

  @override
  Map<String, SearchTenant> get searches => module.searches;

  @override
  Map<String, ShellIconBuilder> get icons => module.icons;

  @override
  Map<String, ControlKind> get controls => module.controls;

  @override
  List<Mount> get mounts => module.mounts;

  @override
  Map<String, Tree<Json>> createInputs() => {
    ...module.createInputs(),
    ...inputs,
  };

  @override
  void onMount(MountedApp app) => module.onMount(app);
}
