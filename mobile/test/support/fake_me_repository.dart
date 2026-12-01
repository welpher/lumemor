import 'package:lumemor/repository/me_models.dart';
import 'package:lumemor/repository/me_repository.dart';

/// The "me" surface's data seam in widget/golden tests: one account and two
/// devices, with the revoke call recorded.
class FakeMeRepository implements MeRepository {
  FakeMeRepository({
    this.profileData = const MeProfile(
      id: 'me-1',
      name: 'Xiaoyu',
      email: 'xiaoyu@example.com',
      isAdmin: false,
    ),
    this.instanceData = const MeInstance(
      address: 'http://192.168.1.20:8244',
      version: '0.1.0',
    ),
    List<MeDevice>? deviceRows,
  }) : deviceRows = [
         ...(deviceRows ??
             [
               MeDevice(
                 id: 'device-this',
                 name: 'This phone',
                 lastSeenAt: DateTime.utc(2026, 12, 1, 8),
                 isCurrent: true,
                 isWeb: false,
               ),
               MeDevice(
                 id: 'device-dad',
                 name: "Dad's phone",
                 lastSeenAt: DateTime.utc(2026, 11, 30, 20, 14),
                 isCurrent: false,
                 isWeb: false,
               ),
             ]),
       ];

  final MeProfile profileData;
  final MeInstance instanceData;
  final List<MeDevice> deviceRows;

  /// Every revoke lands here in order.
  final List<String> calls = [];

  @override
  Future<MeProfile> profile() async => profileData;

  @override
  Future<MeInstance> instance() async => instanceData;

  @override
  Future<List<MeDevice>> devices() async => List.unmodifiable(deviceRows);

  @override
  Future<void> revokeDevice(String id) async {
    calls.add('revoke:$id');
    deviceRows.removeWhere((device) => device.id == id);
  }
}
