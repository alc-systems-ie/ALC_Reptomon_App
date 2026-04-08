import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:friedas_place/models/reptomon_device.dart';

void main() {
  group('ReptomonDevice.tryParse', () {
    test('parses valid 12-byte payload correctly', () {
      final bytes = Uint8List.fromList([
        0xFF, 0xFF, // company_id LE
        0x02,       // device_type
        0x01,       // fw_version
        0x12, 0x0B, // temp_cx100 = 2834 LE
        0x59, 0x0E, // humidity_pctx100 = 3673 LE
        85,         // battery_soc
        0x86, 0x0B, // battery_mv = 2950 LE
        5,          // sample_age_s
      ]);

      final device = ReptomonDevice.tryParse(
        rawBytes: bytes,
        macAddress: 'AA:BB:CC:DD:EE:FF',
        name: 'Vivarium',
        rssi: -42,
      );

      expect(device, isNotNull);
      expect(device!.deviceType, 0x02);
      expect(device.fwVersion, 0x01);
      expect(device.tempCx100, 2834);
      expect(device.humidityPctx100, 3673);
      expect(device.batterySoc, 85);
      expect(device.batteryMv, 2950);
      expect(device.sampleAgeS, 5);
      expect(device.rssi, -42);
      expect(device.name, 'Vivarium');
      expect(device.tempC, 28);
      expect(device.humidityPct, 36);
    });

    test('returns null for wrong company_id', () {
      final bytes = Uint8List.fromList([
        0x00, 0x01, 0x02, 0x01, 0x12, 0x0B, 0x59, 0x0E, 85, 0x86, 0x0B, 5,
      ]);
      final device = ReptomonDevice.tryParse(
        rawBytes: bytes, macAddress: 'AA:BB:CC:DD:EE:FF', name: 'Test', rssi: -50,
      );
      expect(device, isNull);
    });

    test('returns null for wrong device_type', () {
      final bytes = Uint8List.fromList([
        0xFF, 0xFF, 0x99, 0x01, 0x12, 0x0B, 0x59, 0x0E, 85, 0x86, 0x0B, 5,
      ]);
      final device = ReptomonDevice.tryParse(
        rawBytes: bytes, macAddress: 'AA:BB:CC:DD:EE:FF', name: 'Test', rssi: -50,
      );
      expect(device, isNull);
    });

    test('returns null for short payload', () {
      final bytes = Uint8List.fromList([0xFF, 0xFF, 0x02]);
      final device = ReptomonDevice.tryParse(
        rawBytes: bytes, macAddress: 'AA:BB:CC:DD:EE:FF', name: 'Test', rssi: -50,
      );
      expect(device, isNull);
    });

    test('handles negative temperature', () {
      final bytes = Uint8List.fromList([
        0xFF, 0xFF, 0x02, 0x01,
        0x0C, 0xFE, // temp_cx100 = -500 LE
        0x59, 0x0E, 85, 0x86, 0x0B, 5,
      ]);
      final device = ReptomonDevice.tryParse(
        rawBytes: bytes, macAddress: 'AA:BB:CC:DD:EE:FF', name: 'Test', rssi: -50,
      );
      expect(device, isNotNull);
      expect(device!.tempCx100, -500);
      expect(device.tempC, -5);
    });

    test('signalQuality returns correct labels', () {
      expect(ReptomonDevice.signalQuality(-42), 'Strong');
      expect(ReptomonDevice.signalQuality(-50), 'Strong');
      expect(ReptomonDevice.signalQuality(-51), 'Good');
      expect(ReptomonDevice.signalQuality(-70), 'Good');
      expect(ReptomonDevice.signalQuality(-71), 'Weak');
      expect(ReptomonDevice.signalQuality(-85), 'Weak');
      expect(ReptomonDevice.signalQuality(-86), 'Poor');
    });
  });
}
