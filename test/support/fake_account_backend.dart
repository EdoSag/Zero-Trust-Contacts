import 'package:zero_trust_core/testing.dart' as core;
import 'package:zero_trust_core/zero_trust_core.dart';

/// The core's in-memory account ([core.FakeAccountBackendWithEvents]), with
/// the server's real answer to whether an email is a pre-core account that
/// was never upgraded (the core's fake always says no), so the Z21 test
/// still checks that such an account is refused without the raw password.
class FakeAccountBackend extends core.FakeAccountBackendWithEvents {
  FakeAccountBackend({super.onUserChanged});

  @override
  Future<bool> needsLegacySignIn(String email) async {
    final ProfileRecord? p = profiles[email];
    return p != null &&
        p.legacySalt != null &&
        !p.authUpgraded &&
        (p.keys == null || p.keys!.legacyDek);
  }
}
