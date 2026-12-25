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

// #############################################################################
/// A look of plain widgets, for tests that ask what an app does and not how it
/// looks.
///
/// It draws a title between the two corner buttons, the toolbars, the elements
/// of a place, and one line for each page or dialog below it. Search, help and
/// questions are not drawn: use the `shell` of the runtime for them.
class TestLook extends ShellLook {
  /// Constructor
  const TestLook();

  // ...........................................................................
  @override
  Widget buildApp(BuildContext context, ShellRouting routing) =>
      WidgetsApp.router(
        title: routing.title,
        color: backgroundOf(context),
        textStyle: _style,
        debugShowCheckedModeBanner: false,
        routerDelegate: routing.delegate,
        routeInformationParser: routing.parser,
      );

  // ...........................................................................
  @override
  Widget buildFrame(BuildContext context, Widget pages) => ColoredBox(
    color: backgroundOf(context),
    child: DefaultTextStyle(
      style: _style,
      child: Column(
        children: [
          Row(
            children: [
              _cornerButton(UiSlot.navLeft),
              Expanded(
                child: ShellNodeBuilder<Object?>(
                  path: 'slots/${UiSlot.title}',
                  builder: (_, title) => Text('$title'),
                ),
              ),
              _toolbar(UiSlot.toolbar),
              _toolbar(UiSlot.toolbarGlobal),
              _cornerButton(UiSlot.navRight),
            ],
          ),
          Expanded(child: pages),
        ],
      ),
    ),
  );

  // ...........................................................................
  @override
  Widget buildPlace(BuildContext context, Tree<Json> place) => ColoredBox(
    color: backgroundOf(context),
    child: SingleChildScrollView(
      child: Align(
        alignment: Alignment.topLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final element in elementsOf(place)) ElementControl(element),
            for (final child in place.children)
              if (UiNode(child).isPage)
                HelpTarget(
                  node: child,
                  child: _line(
                    '> ${context.text(UiNode(child).label)}',
                    onTap: () => context.runtime.shell.navigate(child.path),
                  ),
                ),
          ],
        ),
      ),
    ),
  );

  // ...........................................................................
  @override
  Color backgroundOf(BuildContext context) => const Color(0xFF204020);

  // ...........................................................................
  /// Draws the ready-made kinds:
  ///
  /// - A tap on a toggle switches it
  /// - A tap on a number adds one step, and starts again behind the largest
  ///   one
  /// - A choice has one line for each option. A tap chooses it.
  /// - A text is an [EditableText]
  @override
  Map<String, ControlBuilder> get controls => {
    UiControl.label: (_, control) => _line(control.label),
    UiControl.toggle: (_, control) => _line(
      '${control.label}: ${control.value == true ? 'on' : 'off'}',
      onTap: () => control.set(control.value != true),
    ),
    UiControl.number: (_, control) => _line(
      ['${control.label}: ${control.value ?? '-'}', ?control.unit].join(' '),
      onTap: () => control.set(_nextNumber(control)),
    ),
    UiControl.choice: (_, control) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _line('${control.label}:'),
        for (final option in control.options)
          _line(
            '${option.isChosen ? '●' : '○'} ${option.label}',
            onTap: () => control.set(option.value),
          ),
      ],
    ),
    UiControl.text: (_, control) => _TextControl(control),
    UiControl.trigger: (_, control) =>
        ExcludeSemantics(child: _line('[${control.label}]')),
  };

  // ...........................................................................
  /// The icons the actions of the shell need
  @override
  Map<String, ShellIconBuilder> get icons => {
    for (final MapEntry(:key, :value) in const {
      'arrowLeft': '←',
      'arrowRight': '→',
      'check': '✓',
      'chevronLeft': '‹',
      'redo2': '↷',
      'search': '?',
      'undo2': '↶',
      'x': '×',
    }.entries)
      key: (_, size, color) => Text(
        value,
        style: TextStyle(fontSize: size, color: color),
      ),
  };

  // ######################
  // Private
  // ######################

  static const _style = TextStyle(color: Color(0xFFFFFFFF), fontSize: 14);

  // ...........................................................................
  static num _nextNumber(ShellControl control) {
    final value = control.value as num?;
    final next = value == null ? control.min : value + control.step;
    return next > control.max ? control.min : next;
  }

  // ...........................................................................
  static Widget _line(String text, {VoidCallback? onTap}) => GestureDetector(
    onTap: onTap,
    child: Padding(padding: const EdgeInsets.all(4), child: Text(text)),
  );

  // ...........................................................................
  static Widget _cornerButton(String slot) => ShellNodeBuilder<Object?>(
    path: 'slots/$slot',
    builder: (_, action) => action == null
        ? const SizedBox(width: 40, height: 40)
        : _button(action as Json),
  );

  // ...........................................................................
  static Widget _toolbar(String slot) => ShellNodeBuilder<Object?>(
    path: 'slots/$slot',
    builder: (_, actions) => Row(
      children: [
        for (final action in (actions! as List).cast<Json>()) _button(action),
      ],
    ),
  );

  // ...........................................................................
  /// The icon is hidden from the semantics: the target says the label
  static Widget _button(Json action) => ShellActionTarget(
    action: action,
    child: SizedBox(
      width: 40,
      height: 40,
      child: Center(
        child: ExcludeSemantics(child: ShellIcon(action['icon'] as String)),
      ),
    ),
  );
}

// #############################################################################
/// A text that can be typed. What is typed between two visits of the field is
/// undone together.
class _TextControl extends StatefulWidget {
  const _TextControl(this.control);

  final ShellControl control;

  @override
  State<_TextControl> createState() => _TextControlState();
}

class _TextControlState extends State<_TextControl> {
  late final _text = TextEditingController(text: _value);
  final _focus = FocusNode();
  final _gesture = ShellGesture();

  String get _value => widget.control.value as String? ?? '';

  // ...........................................................................
  @override
  void initState() {
    super.initState();
    _focus.addListener(_gesture.start);
  }

  // ...........................................................................
  /// Undo and code outside change the value as well
  @override
  void didUpdateWidget(_TextControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_text.text != _value) {
      _text.text = _value;
    }
  }

  // ...........................................................................
  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  // ...........................................................................
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 240,
    child: Row(
      children: [
        ExcludeSemantics(child: TestLook._line('${widget.control.label}:')),
        Expanded(
          child: Semantics(
            label: widget.control.label,
            child: EditableText(
              controller: _text,
              focusNode: _focus,
              style: TestLook._style,
              cursorColor: TestLook._style.color!,
              backgroundCursorColor: TestLook._style.color!,
              onChanged: (text) => widget.control.set(
                text,
                gesture: _gesture.of(widget.control),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
