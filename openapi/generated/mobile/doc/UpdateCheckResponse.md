# lumemor_api.model.UpdateCheckResponse

## Load the model package
```dart
import 'package:lumemor_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**enabled** | **bool** | Whether a check runs at all: both switches -- the settings switch and the deployment's own -- are open (neither one is off) for `true`; either one off answers `false`.  | 
**deploymentDisabled** | **bool** | Whether the deployment's own switch is off (`LUMEMOR_UPDATE_CHECK_DISABLED` is set). The admin setting cannot turn the check back on while it is: the face says why the check is off, and the form does not offer a switch that has no effect.  | 
**status** | [**UpdateCheckStatus**](UpdateCheckStatus.md) |  | 
**currentVersion** | **String** | The running server version -- the build's version string, verbatim (development builds report `dev`, which the comparison cannot rank; such an instance stays `unknown`).  | 
**latestVersion** | **String** | The newest tag the feed named, verbatim including its `v` prefix, or null when no probe has succeeded yet.  | 
**checkedAt** | [**DateTime**](DateTime.md) | When the last probe completed, successful or not; null before the first probe. The settings face renders it as the quiet \"last checked\" line when a probe failed.  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


