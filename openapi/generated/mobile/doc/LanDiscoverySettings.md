# lumemor_api.model.LanDiscoverySettings

## Load the model package
```dart
import 'package:lumemor_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**enabled** | **bool** | Whether the server announces itself on the local network over mDNS. `true` registers the `_lumemor._tcp` service and its TXT record (`version`, plus `scheme=https` on a TLS deployment); `false` withdraws it, immediately. The switch decides only whether the instance can be found -- the address, the QR code and already-paired devices are unaffected.  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


