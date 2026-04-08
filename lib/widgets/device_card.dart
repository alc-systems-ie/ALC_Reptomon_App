import 'package:flutter/material.dart';

import '../models/reptomon_device.dart';
import 'hero_gauge.dart';
import 'status_tile.dart';

class DeviceCard extends StatelessWidget {
  final ReptomonDevice device;
  final bool compact;

  const DeviceCard({
    super.key,
    required this.device,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final gap = compact ? 10.0 : 14.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 24),
      child: Column(
        children: [
          Text(
            device.name,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF4CAF50),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Last update: ${device.sampleAgeS}s ago',
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF666666),
            ),
          ),
          SizedBox(height: compact ? 12 : 20),
          HeroGauge(
            label: 'TEMPERATURE',
            value: '${device.tempC}',
            unit: '°C',
            compact: compact,
          ),
          SizedBox(height: gap),
          HeroGauge(
            label: 'HUMIDITY',
            value: '${device.humidityPct}',
            unit: '%',
            compact: compact,
          ),
          SizedBox(height: gap),
          Row(
            children: [
              StatusTile(
                label: 'BATTERY',
                value: '${device.batterySoc}%',
                progressValue: device.batterySoc / 100.0,
              ),
              SizedBox(width: gap),
              StatusTile(
                label: 'SIGNAL',
                value: '${device.rssi} dBm',
                subtitle: ReptomonDevice.signalQuality(device.rssi),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
