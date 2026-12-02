import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/session.dart';
import 'api_me_repository.dart';
import 'me_models.dart';

/// The "me" surface's data seam: the caller's account, the signed-in device
/// list and the one write the phone owns there (revoking another device).
///
/// READ-ONLY ON THE PHONE (§7.18): no password change, no profile edit and no
/// server management; those stay in the web app.
abstract interface class MeRepository {
  Future<MeProfile> profile();

  Future<List<MeDevice>> devices();

  /// The instance's address and build version (the About group).
  Future<MeInstance> instance();

  Future<void> revokeDevice(String id);
}

/// The no-session answer: an empty account and device list.
class EmptyMeRepository implements MeRepository {
  const EmptyMeRepository();

  @override
  Future<MeProfile> profile() async =>
      const MeProfile(id: '', name: '', email: '', isAdmin: false);

  @override
  Future<List<MeDevice>> devices() async => const [];

  @override
  Future<MeInstance> instance() async => const MeInstance(address: '');

  @override
  Future<void> revokeDevice(String id) async {}
}

final meRepositoryProvider = Provider<MeRepository>((ref) {
  final session = ref.watch(sessionProvider);
  if (!session.isConfigured) return const EmptyMeRepository();
  return ApiMeRepository(session: session, hooks: ref.watch(apiHooksProvider));
});

final meProfileProvider = FutureProvider<MeProfile>(
  (ref) => ref.watch(meRepositoryProvider).profile(),
);

final meDevicesProvider = FutureProvider<List<MeDevice>>(
  (ref) => ref.watch(meRepositoryProvider).devices(),
);

final meInstanceProvider = FutureProvider<MeInstance>(
  (ref) => ref.watch(meRepositoryProvider).instance(),
);
