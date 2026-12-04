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
    this.inviteFailure,
    this.inviteExpiresAt,
    this.inviteTtl = const Duration(minutes: 5),
    this.inviteToken = 'one-time',
    this.now,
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

  /// Overrides [failure] for `createInvite` alone: the mint's 429 and its
  /// network failure are the sheet's own two faces, while the first-run calls
  /// keep whatever [failure] says.
  final PairingFailure? inviteFailure;

  /// What the mint's `expiresAt` says; when null the answer is [now] plus
  /// [inviteTtl] -- the shape the server's own five-minute window has, but
  /// still a value the sheet READS rather than assumes.
  final DateTime? inviteExpiresAt;

  /// The window a mint answers with when [inviteExpiresAt] is unset.
  final Duration inviteTtl;

  /// The fake's clock, when a test scripts one; only the default expiresAt
  /// uses it.
  final DateTime Function()? now;

  /// The secret the mint hands back. A test asserts it never reaches visible
  /// text.
  final String inviteToken;

  /// Every call in order: `probe:<origin>`, `signIn:<origin>:<email>`,
  /// `redeem:<origin>:<token>`, `invite:<origin>`.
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

  @override
  Future<PairingInvite> createInvite({required InstanceAddress address}) async {
    calls.add('invite:${address.origin}');
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (inviteFailure case final inviteFailure?) throw inviteFailure;
    return PairingInvite(
      token: inviteToken,
      expiresAt:
          inviteExpiresAt ?? (now?.call() ?? DateTime.now()).add(inviteTtl),
    );
  }
}
