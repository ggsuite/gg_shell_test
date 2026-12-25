// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// .............................................................................
/// A `testWidgets` for a test that starts a shell.
///
/// The supply chain of a shell checks for a few milliseconds whether its nodes
/// take too long. So this removes the shell at the end of the test and waits,
/// because Flutter lets a test fail that leaves a timer behind.
///
/// - [description], [skip], [timeout] and [tags] are those of `testWidgets`
void testShell(
  String description,
  Future<void> Function(WidgetTester tester) body, {
  bool? skip,
  Timeout? timeout,
  Object? tags,
}) => testWidgets(
  description,
  (tester) async {
    await body(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 50));
  },
  skip: skip,
  timeout: timeout,
  tags: tags,
);
