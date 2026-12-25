// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:ui' show CheckedState, SemanticsAction, SemanticsFlags, Tristate;

import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// .............................................................................
/// Returns what a screen reader finds on the screen, one line for each node,
/// in the order it visits them:
///
/// ```text
/// label = value (hint) [states] <actions>
/// ```
///
/// Each part is only there if there is something to say, e.g.
/// `Undo [button, disabled] <tap>`. A line break within a text is written as
/// ` / `. States and actions have fixed words, which do not change with
/// Flutter. What has no word, such as scrolling, is left out.
///
/// - [of] Only what belongs to this widget. A widget that is merged into a
///   node above it, such as the text of a button, has nothing of its own.
Future<String> semanticsText(WidgetTester tester, {Finder? of}) async {
  final handle = tester.ensureSemantics();
  try {
    await tester.pump();
    final isWanted = of == null ? (_) => true : _belongsTo(of);
    return [
      for (final node in tester.semantics.simulatedAccessibilityTraversal())
        if (isWanted(node)) ?_lineOf(node),
    ].join('\n');
  } finally {
    handle.dispose();
  }
}

// ######################
// Private
// ######################

// .............................................................................
/// Tells whether a node was made by the widget [finder] finds, or by one
/// below it
bool Function(SemanticsNode node) _belongsTo(Finder finder) {
  expect(finder, findsOneWidget);

  final own = <SemanticsNode>{};
  void collect(RenderObject object) {
    if (object.debugSemantics case final node?) {
      own.add(node);
    }
    object.visitChildren(collect);
  }

  collect(finder.evaluate().single.renderObject!);

  return (node) {
    SemanticsNode? next = node;
    while (next != null && !own.contains(next)) {
      next = next.parent;
    }
    return next != null;
  };
}

// .............................................................................
/// Returns null for a node that says nothing
String? _lineOf(SemanticsNode node) {
  final data = node.getSemanticsData();
  final states = _statesOf(data.flagsCollection);
  final actions = [
    for (final (action, word) in _actions)
      if (data.hasAction(action)) word,
  ];

  String text(String value) => value.trim().replaceAll('\n', ' / ');
  final line = [
    if (data.label.isNotEmpty) text(data.label),
    if (data.value.isNotEmpty) '= ${text(data.value)}',
    if (data.hint.isNotEmpty) '(${text(data.hint)})',
    if (states.isNotEmpty) '[${states.join(', ')}]',
    if (actions.isNotEmpty) '<${actions.join(', ')}>',
  ].join(' ');
  return line.isEmpty ? null : line;
}

// .............................................................................
List<String> _statesOf(SemanticsFlags flags) => [
  if (flags.isButton) 'button',
  if (flags.isTextField) 'text field',
  if (flags.isSlider) 'slider',
  if (flags.isLink) 'link',
  if (flags.isHeader) 'header',
  if (flags.isImage) 'image',
  ?switch (flags.isChecked) {
    CheckedState.none => null,
    CheckedState.isTrue => 'checked',
    CheckedState.isFalse => 'unchecked',
    CheckedState.mixed => 'partly checked',
  },
  ?_word(flags.isToggled, isTrue: 'on', isFalse: 'off'),
  ?_word(flags.isSelected, isTrue: 'selected'),
  ?_word(flags.isEnabled, isFalse: 'disabled'),
  ?_word(flags.isExpanded, isTrue: 'expanded', isFalse: 'collapsed'),
  if (flags.isReadOnly) 'read only',
];

// .............................................................................
String? _word(Tristate state, {String? isTrue, String? isFalse}) =>
    switch (state) {
      Tristate.none => null,
      Tristate.isTrue => isTrue,
      Tristate.isFalse => isFalse,
    };

// .............................................................................
const _actions = [
  (SemanticsAction.tap, 'tap'),
  (SemanticsAction.longPress, 'long press'),
  (SemanticsAction.increase, 'increase'),
  (SemanticsAction.decrease, 'decrease'),
  (SemanticsAction.setText, 'set text'),
  (SemanticsAction.dismiss, 'dismiss'),
];
