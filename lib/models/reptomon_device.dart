import 'dart:typed_data';

class ReptomonDevice {
  final String macAddress;
  final String name;
  final int deviceType;
  final int fwVersion;
  final int tempCx100;
  final int humidityPctx100;
  final int batterySoc;
  final int batteryMv;
  final int sampleAgeS;
  final int rssi;
  final DateTime lastSeen;

  ReptomonDevice({
    required this.macAddress,
    required this.name,
    required this.deviceType,
    required this.fwVersion,
    required this.tempCx100,
    required this.humidityPctx100,
    required this.batterySoc,
    required this.batteryMv,
    required this.sampleAgeS,
    required this.rssi,
    DateTime? lastSeen,
  }) : lastSeen = lastSeen ?? DateTime.now();

  int get tempC => tempCx100 ~/ 100;
  int get humidityPct => humidityPctx100 ~/ 100;

  static const int _companyId = 0xFFFF;
  static const int _deviceTypeReptomon = 0x02;
  static const int _payloadLength = 12;

  static String signalQuality(int rssi) {
    if (rssi >= -50) return 'Strong';
    if (rssi >= -70) return 'Good';
    if (rssi >= -85) return 'Weak';
    return 'Poor';
  }

  static ReptomonDevice? tryParse({
    required Uint8List rawBytes,
    required String macAddress,
    required String name,
    required int rssi,
  }) {
    if (rawBytes.length < _payloadLength) return null;

    final data = ByteData.sublistView(rawBytes);
    final companyId = data.getUint16(0, Endian.little);
    if (companyId != _companyId) return null;

    final deviceType = data.getUint8(2);
    if (deviceType != _deviceTypeReptomon) return null;

    return ReptomonDevice(
      macAddress: macAddress,
      name: name,
      deviceType: deviceType,
      fwVersion: data.getUint8(3),
      tempCx100: data.getInt16(4, Endian.little),
      humidityPctx100: data.getUint16(6, Endian.little),
      batterySoc: data.getUint8(8),
      batteryMv: data.getUint16(9, Endian.little),
      sampleAgeS: data.getUint8(11),
      rssi: rssi,
    );
  }
}
