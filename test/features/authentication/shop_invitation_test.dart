import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/features/authentication/domain/shop_invitation.dart';

void main() {
  test('invitation payload encodes and parses its opaque token', () {
    final payload = InvitationPayload(
      version: InvitationPayload.currentVersion,
      token: List.filled(48, 'a').join(),
    );

    expect(InvitationPayload.parse(payload.encode()).token, payload.token);
  });

  test('invitation parser rejects malformed or unsupported invitations', () {
    expect(
      () => InvitationPayload.parse('https://example.test/join?t=${'a' * 48}'),
      throwsFormatException,
    );
    expect(
      () => InvitationPayload.parse('khata-join://2/?t=${'a' * 48}'),
      throwsFormatException,
    );
    expect(
      () => InvitationPayload.parse('khata-join://1/?t=short'),
      throwsFormatException,
    );
  });
}
