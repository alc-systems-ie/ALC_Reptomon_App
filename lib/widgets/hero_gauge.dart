import 'package:flutter/material.dart';

class HeroGauge extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final bool compact;

  const HeroGauge({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final numberSize = compact ? 40.0 : 56.0;
    final unitSize = compact ? 20.0 : 28.0;
    final padding = compact ? 12.0 : 24.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: const Color(0xFF2A3E2A),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF81C784),
              fontWeight: FontWeight.w400,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: numberSize,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              Text(
                unit,
                style: TextStyle(
                  fontSize: unitSize,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFFAAAAAA),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
