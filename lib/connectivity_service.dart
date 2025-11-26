import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

class ConnectivityService extends ChangeNotifier {
  bool _isOnline = false;
  bool get isOnline => _isOnline;

  ConnectivityService() {
    _checkConnectivity();

    // Écoute des changements de connectivité
    Connectivity().onConnectivityChanged.listen((results) {
      // results est une List<ConnectivityResult>
      final connected = results.any((r) => r != ConnectivityResult.none);
      _updateConnectionStatus(connected);
    });
  }

  Future<void> _checkConnectivity() async {
    final result = await Connectivity().checkConnectivity();
    // checkConnectivity renvoie un ConnectivityResult, donc on transforme en bool
    final connected = result != ConnectivityResult.none;
    _updateConnectionStatus(connected);
  }

  void _updateConnectionStatus(bool connected) {
    if (_isOnline != connected) {
      _isOnline = connected;
      notifyListeners();
    }
  }
}
