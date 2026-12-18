import 'package:flutter/foundation.dart';

/// Holds an invitation captured before the user signed in so it can be
/// applied automatically after authentication completes.
///
/// A prospective member can scan a QR code or enter a 6-digit code directly
/// from the sign-in screen. Since redeeming an invitation requires an
/// authenticated account, the captured value is stored here, the user is sent
/// to sign up / sign in, and the membership gate consumes it afterwards.
class JoinIntent extends ChangeNotifier {
  String? _token;
  String? _code;

  String? get token => _token;
  String? get code => _code;

  bool get hasPending => _token != null || _code != null;

  void setToken(String token) {
    _token = token;
    _code = null;
    notifyListeners();
  }

  void setCode(String code) {
    _code = code;
    _token = null;
    notifyListeners();
  }

  void clear() {
    _token = null;
    _code = null;
    notifyListeners();
  }
}
