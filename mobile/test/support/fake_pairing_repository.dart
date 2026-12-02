import 'package:lumemor/core/session.dart';
import 'package:lumemor/pairing/pairing_models.dart';
import 'package:lumemor/pairing/pairing_repository.dart';

/// The first-run flow's data seam in widget/golden tests: one call per step,
/// with every call recorded and every outcome scripted.
class FakePairingRepository implements PairingRepository {
  FakePairingRepository({
    this.instanceInfo = const InstanceInfo(
      version: '0.1.0',
      initialized: true,
      pairingEnabled: true,
    ),
    this.failure,
    this.delay = Duration.zero,
    Session? session,
  }) : session =
           session ??
           const Session(
             baseUrl: 'http://192.168.1.8:8244',
             token: 'paired-token',
           );

  /// What `GET /server/info` answers.
  final InstanceInfo instanceInfo;

  /// When set, every call throws it instead of answering.
  final PairingFailure? failure;

  /// How long a call takes; a widget test uses it to observe the busy face.
  final Duration delay;

  /// What a successful sign-in or redemption hands back.
  final Session session;

  /// Every call in order: `probe:<origin>`, `signIn:<origin>:<email>`,
  /// `redeem:<origin>:<token>`.
  final List<String> calls = [];

  @override
  Future<InstanceInfo> probe(InstanceAddress address) async {
    calls.add('probe:${address.origin}');
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (failure case final failure?) throw failure;
    return instanceInfo;
  }

  @override
  Future<Session> signIn({
    required InstanceAddress address,
    required String email,
    required String password,
  }) async {
    calls.add('signIn:${address.origin}:$email');
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (failure case final failure?) throw failure;
    return session;
  }

  @override
  Future<Session> redeem({
    required InstanceAddress address,
    required PairingCode code,
  }) async {
    calls.add('redeem:${address.origin}:${code.token}');
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (failure case final failure?) throw failure;
    return session;
  }
}
