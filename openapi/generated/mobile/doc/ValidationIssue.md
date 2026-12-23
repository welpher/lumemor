# lumemor_api.model.ValidationIssue

## Load the model package
```dart
import 'package:lumemor_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**path** | **BuiltList&lt;String&gt;** | The offending field's JSON path from the request root (`[\"body\"]` for the request body itself).  | 
**code** | **String** | The reason's stable code. The client localizes it as the `validation_<code>` i18n key, narrowed by `format` or `unit` where the code carries one.  | 
**message** | **String** | English technical description for debugging. | 
**format** | **String** | The expected shape of an `invalid_format` value. | [optional] 
**unit** | **String** | The unit a length bound counts. | [optional] 
**minimum** | **double** | The smallest allowed value (or length). | [optional] 
**maximum** | **double** | The largest allowed value (or length). | [optional] 
**inclusive** | **bool** | Whether the `minimum` / `maximum` bound includes its endpoint. | [optional] 
**exact** | **int** | The exact length the value must have. | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


