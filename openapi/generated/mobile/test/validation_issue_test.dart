import 'package:test/test.dart';
import 'package:lumemor_api/lumemor_api.dart';

// tests for ValidationIssue
void main() {
  final instance = ValidationIssueBuilder();
  // TODO add properties to the builder and call build()

  group(ValidationIssue, () {
    // The offending field's JSON path from the request root (`[\"body\"]` for the request body itself). 
    // BuiltList<String> path
    test('to test the property `path`', () async {
      // TODO
    });

    // The reason's stable code. The client localizes it as the `validation_<code>` i18n key, narrowed by `format` or `unit` where the code carries one. 
    // String code
    test('to test the property `code`', () async {
      // TODO
    });

    // English technical description for debugging.
    // String message
    test('to test the property `message`', () async {
      // TODO
    });

    // The expected shape of an `invalid_format` value.
    // String format
    test('to test the property `format`', () async {
      // TODO
    });

    // The unit a length bound counts.
    // String unit
    test('to test the property `unit`', () async {
      // TODO
    });

    // The smallest allowed value (or length).
    // double minimum
    test('to test the property `minimum`', () async {
      // TODO
    });

    // The largest allowed value (or length).
    // double maximum
    test('to test the property `maximum`', () async {
      // TODO
    });

    // Whether the `minimum` / `maximum` bound includes its endpoint.
    // bool inclusive
    test('to test the property `inclusive`', () async {
      // TODO
    });

    // The exact length the value must have.
    // int exact
    test('to test the property `exact`', () async {
      // TODO
    });

  });
}
