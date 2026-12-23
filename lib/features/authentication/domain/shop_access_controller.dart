import 'package:flutter/foundation.dart';

import 'shop_membership.dart';

class ShopAccessController extends ChangeNotifier {
  ShopMemberAccessState _state = ShopMemberAccessState.active;
  String? _cleanupError;

  ShopMemberAccessState get state => _state;
  String? get cleanupError => _cleanupError;

  void updateState(ShopMemberAccessState state) {
    if (_state == state) return;
    _state = state;
    _cleanupError = null;
    notifyListeners();
  }

  void reportCleanupError(Object error) {
    _cleanupError = error.toString();
    notifyListeners();
  }
}
