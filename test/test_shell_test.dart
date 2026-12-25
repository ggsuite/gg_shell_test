// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gg_shell/gg_shell.dart';
import 'package:gg_shell_test/gg_shell_test.dart';

import 'garden.dart';

void main() {
  group('testShell(description, body)', () {
    // Flutter lets a test fail that leaves a timer behind
    testShell('leaves no timer of a shell behind', (tester) async {
      final runtime = ShellRuntime(const TestGarden());
      addTearDown(runtime.dispose);
      await tester.pumpWidget(
        ShellApp(runtime: runtime, look: const TestLook()),
      );
    });

    var isGone = false;
    testShell('removes what is shown', (tester) async {
      await tester.pumpWidget(_Probe(onDispose: () => isGone = true));
      Timer(const Duration(milliseconds: 40), () {});
      expect(isGone, isFalse);
    });
    test('at the end of the body', () => expect(isGone, isTrue));

    testShell(
      'hands skip on',
      (_) async => fail('must not run'),
      skip: true,
      timeout: const Timeout(Duration(seconds: 1)),
    );
  });
}

class _Probe extends StatefulWidget {
  const _Probe({required this.onDispose});

  final VoidCallback onDispose;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}
