// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_shell_test/gg_shell_test.dart';
import 'package:flutter_test/flutter_test.dart' show expect, group, test;

void main() {
  group('GgShellTest', () {
    test('greets with the greeting', () {
      expect(const GgShellTest(greeting: 'Hi').greet('Ada'), 'Hi, Ada!');
    });

    test('example() greets with Hello', () {
      expect(GgShellTest.example().greet('Ada'), 'Hello, Ada!');
      expect(GgShellTest.example(greeting: 'Hey').greeting, 'Hey');
    });
  });
}
