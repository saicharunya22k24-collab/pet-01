import 'dart:convert';
import 'dart:math';

class ShareLink {
  final String token;
  final String petId;
  final DateTime expiresAt;
  final bool revoked;

  const ShareLink({
    required this.token,
    required this.petId,
    required this.expiresAt,
    this.revoked = false,
  });

  bool get isActive => !revoked && DateTime.now().isBefore(expiresAt);

  ShareLink revoke() => ShareLink(
        token: token,
        petId: petId,
        expiresAt: expiresAt,
        revoked: true,
      );

  String buildUrl(String baseUrl) => '$baseUrl/passport/$token';
}

class ShareLinkService {
  ShareLink createLink({
    required String petId,
    Duration ttl = const Duration(days: 7),
  }) {
    final rng = Random.secure();
    final bytes = List<int>.generate(24, (_) => rng.nextInt(256));
    final token = base64UrlEncode(bytes).replaceAll('=', '');
    return ShareLink(
      token: token,
      petId: petId,
      expiresAt: DateTime.now().add(ttl),
    );
  }
}
