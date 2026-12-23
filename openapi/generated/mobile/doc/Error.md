# lumemor_api.model.Error

## Load the model package
```dart
import 'package:lumemor_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**code** | **String** | Stable error code. The i18n translation key is the lowercase form of this value.  | 
**message** | **String** | English technical description for debugging. | [optional] 
**details** | [**BuiltMap&lt;String, JsonObject&gt;**](JsonObject.md) | Optional structured context, shaped by `code`. A `VALIDATION_FAILED` envelope carries `issues` -- the list of `ValidationIssue` entries the client localizes -- together with the legacy `fields` list (each issue's dotted path, kept for older clients) and, on the album write faces, the `key` / `count` message-key exception. Its shape is code-specific.  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


