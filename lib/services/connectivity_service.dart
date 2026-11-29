import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Observes whether the device currently has a network interface
/// (Wi‑Fi / cellular / ethernet). Sync runs only while [isOnline] is true.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  final _controller = StreamController<bool>.broadcast();

  StreamSubscription<List<ConnectivityResult>>? _sub;
  bool _lastDeviceOnline = true;

  bool get isOnline => _lastDeviceOnline;

  Stream<bool> get onStatusChanged => _controller.stream;

  Future<void> start() async {
    final initial = await _connectivity.checkConnectivity();
    _lastDeviceOnline = _isOnline(initial);
    _emit();

    _sub = _connectivity.onConnectivityChanged.listen((results) {
      _lastDeviceOnline = _isOnline(results);
      _emit();
    });
  }

  bool _isOnline(List<ConnectivityResult> results) {
    if (results.isEmpty) return false;
    return results.any((r) => r != ConnectivityResult.none);
  }

  void _emit() {
    if (!_controller.isClosed) {
      _controller.add(isOnline);
    }
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    await _controller.close();
  }
}
