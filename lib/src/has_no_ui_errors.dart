// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter_test/flutter_test.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_core/gg_shell_core.dart';

// .............................................................................
/// Matches a [ShellRuntime] whose UI tree has no mistakes: unknown actions and
/// kinds of controls, missing labels, values nobody owns.
///
/// ```dart
/// expect(runtime, hasNoUiErrors(look: look, languages: ['en', 'de']));
/// ```
///
/// - [look] If given, it has to draw all icons and controls
/// - [languages] If given, all texts that have languages need these ones
Matcher hasNoUiErrors({ShellLook? look, List<String>? languages}) =>
    _HasNoUiErrors(look, languages);

// #############################################################################
class _HasNoUiErrors extends Matcher {
  const _HasNoUiErrors(this.look, this.languages);

  final ShellLook? look;
  final List<String>? languages;

  // ...........................................................................
  @override
  bool matches(Object? item, Map<Object?, Object?> matchState) =>
      item is ShellRuntime && _errorsOf(item).isEmpty;

  // ...........................................................................
  @override
  Description describe(Description description) =>
      description.add('a shell without mistakes in its UI tree');

  // ...........................................................................
  @override
  Description describeMismatch(
    Object? item,
    Description mismatchDescription,
    Map<Object?, Object?> matchState,
    bool verbose,
  ) => mismatchDescription.add(
    item is ShellRuntime
        ? ['has these mistakes:', ..._errorsOf(item)].join('\n  - ')
        : 'is no ShellRuntime',
  );

  // ...........................................................................
  List<String> _errorsOf(ShellRuntime runtime) {
    final check = UiCheck(
      runtime.tree,
      actions: runtime.shell.actions.keys.toSet(),
      checks: runtime.shell.checks,
      languages: languages,
    );
    return [
      ...check.errors,
      if (languages != null)
        for (final text in check.missingTranslations)
          'a translation is missing: $text',
      if (look case final look?) ...missingInLook(runtime, look),
    ];
  }
}
