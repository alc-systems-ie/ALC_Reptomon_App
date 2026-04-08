import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/reptomon_scanner.dart';
import '../widgets/device_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReptomonScanner>().startScan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A2E1A),
      body: SafeArea(
        child: Consumer<ReptomonScanner>(
          builder: (context, scanner, _) {
            final devices = scanner.devices;

            if (devices.isEmpty) {
              return _buildScanningState();
            }

            if (devices.length == 1) {
              return _buildSingleDevice(devices.first);
            }

            return _buildDeviceList(devices);
          },
        ),
      ),
    );
  }

  Widget _buildScanningState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              color: Color(0xFF4CAF50),
              strokeWidth: 2,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Scanning for devices...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleDevice(device) {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: DeviceCard(device: device),
        ),
      ),
    );
  }

  Widget _buildDeviceList(devices) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 20),
      itemCount: devices.length,
      separatorBuilder: (_, __) => const SizedBox(height: 24),
      itemBuilder: (context, index) {
        return DeviceCard(device: devices[index], compact: true);
      },
    );
  }
}
