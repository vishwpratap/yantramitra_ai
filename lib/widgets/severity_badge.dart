import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class SeverityBadge extends StatelessWidget {
  final String severity;
  final String language;

  const SeverityBadge({
    super.key,
    required this.severity,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.getSeverityColor(severity);
    final label = AppColors.getSeverityLabel(severity, language);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
