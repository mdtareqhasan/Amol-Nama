import 'dart:async';

import 'package:google_sign_in/google_sign_in.dart';

/// Signed-in Google identity plus a way to obtain an authorized HTTP client.
/// Tokens are never persisted by this class; the platform SDK owns them.
class GoogleSession {
  GoogleSession({
    required this.email,
    required this.displayName,
    required this.account,
  });

  final String email;
  final String displayName;
  final GoogleSignInAccount account;

  @override
  String toString() => 'GoogleSession($email)';
}

class GoogleAuthException implements Exception {
  GoogleAuthException(this.code, this.message);
  final String code;
  final String message;

  @override
  String toString() => 'GoogleAuthException($code): $message';
}

/// Wraps `google_sign_in` v7. Scopes are requested explicitly and kept as
/// narrow as the product allows.
class GoogleAuthService {
  GoogleAuthService({GoogleSignIn? signIn})
    : _signIn = signIn ?? GoogleSignIn.instance;

  final GoogleSignIn _signIn;
  bool _initialized = false;

  /// Sheets + Drive file scope (files created or opened by this app) plus the
  /// identity scopes the SDK always needs.
  static const List<String> scopes = <String>[
    'https://www.googleapis.com/auth/spreadsheets',
    'https://www.googleapis.com/auth/drive.file',
    'https://www.googleapis.com/auth/userinfo.email',
    'https://www.googleapis.com/auth/userinfo.profile',
  ];

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await _signIn.initialize(
      clientId: _webClientId.isEmpty ? null : _webClientId,
      serverClientId: _serverClientId.isEmpty ? null : _serverClientId,
    );
    _initialized = true;
  }

  /// Web OAuth client ID. Only read by `google_sign_in_web`; on Android and
  /// iOS the plugin ignores it and uses the platform configuration instead.
  /// Supplied at build time with `--dart-define=GOOGLE_CLIENT_ID=...`.
  static const String _webClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue:
        '585212740900-dc77md7en5bs3vf5g6shq01l3htt4b84.apps.googleusercontent.com',
  );

  /// WEB application OAuth client ID, passed to Android as `serverClientId`.
  /// This must be a *Web* client (type 3) from the same Google Cloud project
  /// as the Android client — using the Android client's own ID here causes
  /// `DEVELOPER_ERROR [28444]`. Supply at build time:
  /// `--dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>.apps.googleusercontent.com`
  /// (or add a `google-services.json` containing a web client entry).
  static const String _serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        '585212740900-dc77md7en5bs3vf5g6shq01l3htt4b84.apps.googleusercontent.com',
  );

  Future<GoogleSession?> restore() async {
    await _ensureInitialized();
    try {
      final account = await _signIn.attemptLightweightAuthentication();
      return account == null ? null : _toSession(account);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw _friendly(e);
    }
  }

  /// Maps the opaque AndroidCredentialManager `DEVELOPER_ERROR` (28444:
  /// "Developer console is not set up correctly") to an actionable message.
  /// That error means this package + signing SHA-1 has no Android OAuth
  /// client in the same Google Cloud project as the server (web) client id.
  static GoogleAuthException _friendly(GoogleSignInException e) {
    final description = e.description ?? '';
    if (description.contains('serverClientId')) {
      return GoogleAuthException(
        e.code.name,
        'Google সাইন-ইন সেটআপ হয়নি: Web OAuth client ID দরকার '
        '(--dart-define=GOOGLE_SERVER_CLIENT_ID=...) অথবা google-services.json দিন।',
      );
    }
    if (description.contains('28404') || description.contains('ID token')) {
      return GoogleAuthException(
        e.code.name,
        'Google অ্যাকাউন্টের ID token পেতে ব্যর্থ হয়েছে (28404)। '
        'অ্যাপটি বন্ধ করে আবার চেষ্টা করুন; বারবার হলে ফোন restart করুন, '
        'অথবা Settings > Apps > Google Play services > Storage > Clear cache '
        'করে আবার চেষ্টা করুন।',
      );
    }
    if (description.contains('Developer console') ||
        description.contains('28444')) {
      return GoogleAuthException(
        e.code.name,
        'Google সাইন-ইন সেটআপ অসম্পূর্ণ: একই Google Cloud প্রজেক্টে package '
        'com.amolnama.amolnama ও এই বিল্ডের SHA-1 দিয়ে Android OAuth client '
        'তৈরি করুন, তারপর আবার চেষ্টা করুন।',
      );
    }
    return GoogleAuthException(
      e.code.name,
      description.isEmpty ? 'Google সাইন-ইন ব্যর্থ হয়েছে' : description,
    );
  }

  Future<GoogleSession> _signInOnce() async {
    final account = await _signIn.authenticate(scopeHint: scopes);
    // Ask for the API scopes right after authentication while we still have
    // a user gesture; a null result means the user declined.
    await account.authorizationClient.authorizeScopes(scopes);
    return _toSession(account);
  }

  Future<GoogleSession> signIn() async {
    await _ensureInitialized();
    try {
      return await _signInOnce();
    } on GoogleSignInException catch (e) {
      // Credential Manager ID-token failures (28404) are often transient:
      // retry the whole flow once before surfacing the error.
      final description = e.description ?? '';
      final idTokenFailure =
          description.contains('28404') || description.contains('ID token');
      if (idTokenFailure && e.code != GoogleSignInExceptionCode.canceled) {
        await Future<void>.delayed(const Duration(seconds: 1));
        try {
          return await _signInOnce();
        } on GoogleSignInException catch (retryError) {
          throw _friendly(retryError);
        }
      }
      throw _friendly(e);
    }
  }

  Future<Map<String, String>> authorizationHeaders(
    GoogleSession session, {
    bool prompt = false,
  }) async {
    final headers = await session.account.authorizationClient
        .authorizationHeaders(scopes, promptIfNecessary: prompt);
    if (headers == null) {
      if (!prompt) return const <String, String>{};
      throw GoogleAuthException(
        'no-authorization',
        'Google Sheet/Drive অনুমতি পাওয়া যায়নি',
      );
    }
    return headers;
  }

  Future<void> signOut() async {
    await _ensureInitialized();
    await _signIn.signOut();
  }

  /// Drops the cached access token after a 401 so the next call re-authorizes.
  Future<void> clearToken(GoogleSession session, String accessToken) async {
    await session.account.authorizationClient.clearAuthorizationToken(
      accessToken: accessToken,
    );
  }

  GoogleSession _toSession(GoogleSignInAccount account) => GoogleSession(
    email: account.email,
    displayName: account.displayName ?? account.email.split('@').first,
    account: account,
  );
}
