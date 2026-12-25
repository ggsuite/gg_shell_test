// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'shell_finders.dart';

// #############################################################################
/// Gestures at the nodes of a UI tree. Each one waits until everything has
/// settled.
extension ShellGestures on WidgetTester {
  // ...........................................................................
  /// Taps the center of what [finder] finds
  Future<void> tapAndSettle(Finder finder) async {
    await tap(finder);
    await pumpAndSettle();
  }

  // ...........................................................................
  /// Taps the center of the node with this [path], see
  /// [ShellFinders.shellNode].
  ///
  /// A control with several parts, such as a choice, is tapped by its parts:
  /// look for them with `find.descendant`.
  Future<void> tapNode(String path) => tapAndSettle(find.shellNode(path));

  // ...........................................................................
  /// Drags the node with this [path] by [offset], starting at its center
  Future<void> dragNode(String path, Offset offset) async {
    await drag(find.shellNode(path), offset);
    await pumpAndSettle();
  }

  // ...........................................................................
  /// Replaces the text in the field of the node with this [path]
  Future<void> enterTextAt(String path, String text) async {
    final field = find.descendant(
      of: find.shellNode(path),
      matching: find.byType(EditableText),
    );
    // `enterText` does not say what it has looked for
    expect(field, findsOneWidget);
    await enterText(field, text);
    await pumpAndSettle();
  }
}
