import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../models/reptomon_device.dart';

class ReptomonScanner extends ChangeNotifier {
  final Map<String, ReptomonDevice> _devices = {};
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  Timer? _expiryTimer;
  bool _isScanning = false;

  static const Duration _expiryDuration = Duration(seconds: 10);
  static const Duration _expiryCheckInterval = Duration(seconds: 1);

  List<ReptomonDevice> get devices => _devices.values.toList();
  bool get isScanning => _isScanning;

  Future<void> startScan() async {
    if (_isScanning) return;

    // Wait for Bluetooth adapter to be ready (iOS needs this).
    await FlutterBluePlus.adapterState
        .where((state) => state == BluetoothAdapterState.on)
        .first
        .timeout(const Duration(seconds: 10), onTimeout: () => BluetoothAdapterState.on);

    _isScanning = true;
    _scanSubscription = FlutterBluePlus.onScanResults.listen(_onScanResults);

    FlutterBluePlus.startScan(
      continuousUpdates: true,
      androidScanMode: AndroidScanMode.lowLatency,
    );

    _expiryTimer = Timer.periodic(_expiryCheckInterval, (_) => _removeExpired());
    notifyListeners();
  }

  void stopScan() {
    if (!_isScanning) return;

    FlutterBluePlus.stopScan();
    _scanSubscription?.cancel();
    _scanSubscription = null;
    _expiryTimer?.cancel();
    _expiryTimer = null;
    _isScanning = false;
    notifyListeners();
  }

  void _onScanResults(List<ScanResult> results) {
    bool changed = false;

    for (final result in results) {
      final msd = result.advertisementData.manufacturerData;
      if (msd.isEmpty) continue;

      // Debug: log what we receive.
      debugPrint('BLE scan: ${result.device.remoteId} name=${result.advertisementData.advName} msd=$msd rssi=${result.rssi}');

      // flutter_blue_plus returns msd as Map<int, List<int>> keyed by company ID.
      final entry = msd.entries.first;
      final companyId = entry.key;
      final rawData = entry.value;

      // Reconstruct full payload: company_id (2 bytes LE) + data.
      final fullPayload = Uint8List(2 + rawData.length);
      fullPayload[0] = companyId & 0xFF;
      fullPayload[1] = (companyId >> 8) & 0xFF;
      fullPayload.setRange(2, 2 + rawData.length, rawData);

      final device = ReptomonDevice.tryParse(
        rawBytes: fullPayload,
        macAddress: result.device.remoteId.str,
        name: result.advertisementData.advName.isNotEmpty
            ? result.advertisementData.advName
            : 'Reptomon',
        rssi: result.rssi,
      );

      if (device != null) {
        _devices[device.macAddress] = device;
        changed = true;
      }
    }

    if (changed) notifyListeners();
  }

  void _removeExpired() {
    final now = DateTime.now();
    final before = _devices.length;
    _devices.removeWhere(
      (_, device) => now.difference(device.lastSeen) > _expiryDuration,
    );
    if (_devices.length != before) notifyListeners();
  }

  @override
  void dispose() {
    stopScan();
    super.dispose();
  }
}
