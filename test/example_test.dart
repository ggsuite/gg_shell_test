// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../example/gg_shell_test_example.dart' as example;

void main() {
  group('example', example.main);

  test('README.md shows the example', () {
    final code = File('example/gg_shell_test_example.dart').readAsStringSync();
    expect(File('README.md').readAsStringSync(), contains(code.trim()));
  });
}
