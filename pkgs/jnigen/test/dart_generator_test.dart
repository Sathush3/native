// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:jnigen/src/bindings/dart_generator.dart';
import 'package:test/test.dart';

import 'test_util/test_util.dart';

void main() async {
  await checkLocallyBuiltDependencies();

  test('OutsideInBuffer', () {
    final buffer = OutsideInBuffer();
    buffer.appendLeft('f(');
    buffer.prependRight('x)');
    buffer.appendLeft('g(');
    buffer.prependRight('y) + ');
    expect(buffer.toString(), 'f(g(y) + x)');
  });

  group('escapeDartString', () {
    test('leaves ordinary text unchanged', () {
      expect(
        escapeDartString('Use another method instead.'),
        'Use another method instead.',
      );
    });

    test('escapes backspace', () {
      expect(
        escapeDartString('\b'),
        r'\b',
      );
    });

    test('escapes newline', () {
      expect(
        escapeDartString('\n'),
        r'\n',
      );
    });

    test('escapes form feed', () {
      expect(
        escapeDartString('\f'),
        r'\f',
      );
    });

    test('escapes vertical tab', () {
      expect(
        escapeDartString('\v'),
        r'\v',
      );
    });

    test('escapes carriage return', () {
      expect(
        escapeDartString('\r'),
        r'\r',
      );
    });

    test('escapes tab', () {
      expect(
        escapeDartString('\t'),
        r'\t',
      );
    });

    test('escapes single quote', () {
      expect(
        escapeDartString("'"),
        r"\'",
      );
    });

    test('escapes backslash', () {
      expect(
        escapeDartString('\\'),
        r'\\',
      );
    });

    test('escapes dollar sign', () {
      expect(
        escapeDartString(r'$'),
        r'\$',
      );
    });

    test('preserves unicode text', () {
      expect(
        escapeDartString('Deprecated café'),
        'Deprecated café',
      );
    });

    test('escapes mixed text correctly', () {
      expect(
        escapeDartString('Hello\nWorld\t\$100'),
        r'Hello\nWorld\t\$100',
      );
    });
  });

  group('formatDartFormatFailureMessage', () {
    test('shows stderr and ^3.3.0 hint for inline-class error', () {
      const stderr = '''
Could not format because the source could not be parsed:
line 10, column 1: This requires the 'inline-class' language feature.
''';

      final message = formatDartFormatFailureMessage(
        exitCode: 65,
        stdout: '',
        stderr: stderr,
      );

      expect(message, contains('exit code 65'));
      expect(message, contains('syntax error in bindings'));
      expect(message, contains(stderr));
      expect(message, contains('^3.3.0'));
      expect(message, isNot(contains('dart format stdout:')));
    });

    test('shows stderr and stdout without hint for other errors', () {
      const stderr = 'line 1, column 5: Expected to find ";".\n';
      const stdout = 'Formatted 0 files.\n';

      final message = formatDartFormatFailureMessage(
        exitCode: 65,
        stdout: stdout,
        stderr: stderr,
      );

      expect(message, contains('exit code 65'));
      expect(message, contains('syntax error in bindings'));
      expect(message, contains(stderr));
      expect(message, contains(stdout));
      expect(message, isNot(contains('^3.3.0')));
      expect(message, isNot(contains('Hint:')));
    });
  });
}
