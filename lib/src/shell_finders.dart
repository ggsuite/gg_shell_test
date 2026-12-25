// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_shell/gg_shell.dart';

// #############################################################################
/// Finds what a shell shows by the ids and paths of the UI tree, whatever the
/// look draws and whatever language is shown
extension ShellFinders on CommonFinders {
  // ...........................................................................
  /// Finds what shows the node with this [path], e.g. `/beds/water`: its
  /// `ElementControl`, or the `HelpTarget` a view has put around it.
  ///
  /// The path is the one of the node within the UI tree, without the key of
  /// the root. A widget within another one of the same node is left out.
  Finder shellNode(String path) => _NodeFinder(path);

  // ...........................................................................
  /// Finds the buttons that run the action with this [id], e.g. `undo`
  Finder shellAction(String id) => find.byWidgetPredicate(
    (widget) => widget is ShellActionTarget && widget.action['action'] == id,
    description: 'button of the action "$id"',
  );

  // ...........................................................................
  /// Finds the icons with this [id], e.g. `undo2`
  Finder shellIcon(String id) => find.byWidgetPredicate(
    (widget) => widget is ShellIcon && widget.id == id,
    description: 'icon "$id" of the shell',
  );
}

// #############################################################################
class _NodeFinder extends MatchFinder {
  _NodeFinder(this.path);

  final String path;

  @override
  String get description => 'node "$path" of the UI tree';

  // ...........................................................................
  @override
  bool matches(Element candidate) {
    if (!_shows(candidate.widget)) {
      return false;
    }

    var isOutermost = true;
    candidate.visitAncestorElements((ancestor) {
      isOutermost = !_shows(ancestor.widget);
      return isOutermost;
    });
    return isOutermost;
  }

  // ...........................................................................
  bool _shows(Widget widget) => switch (widget) {
    ElementControl(:final element) => element.path == path,
    HelpTarget(:final node) => node.path == path,
    _ => false,
  };
}
