import 'package:test/test.dart';
import 'package:lumemor_api/lumemor_api.dart';

// tests for Error
void main() {
  final instance = ErrorBuilder();
  // TODO add properties to the builder and call build()

  group(Error, () {
    // Stable error code. The i18n translation key is the lowercase form of this value. 
    // String code
    test('to test the property `code`', () async {
      // TODO
    });

    // English technical description for debugging.
    // String message
    test('to test the property `message`', () async {
      // TODO
    });

    // Optional structured context, shaped by `code`. A `VALIDATION_FAILED` envelope carries `issues` -- the list of `ValidationIssue` entries the client localizes -- together with the legacy `fields` list (each issue's dotted path, kept for older clients) and, on the album write faces, the `key` / `count` message-key exception. Its shape is code-specific. 
    // BuiltMap<String, JsonObject> details
    test('to test the property `details`', () async {
      // TODO
    });

  });
}
