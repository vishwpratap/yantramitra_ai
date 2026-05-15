import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF2E7D32);
  static const Color primaryDark = Color(0xFF1B5E20);
  static const Color secondary = Color(0xFF4CAF50);
  
  static const Color severityGreen = Color(0xFF4CAF50);
  static const Color severityOrange = Color(0xFFFF9800);
  static const Color severityRed = Color(0xFFF44336);
  
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFD32F2F);
  
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  
  static Color getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'green':
        return severityGreen;
      case 'orange':
        return severityOrange;
      case 'red':
        return severityRed;
      default:
        return severityGreen;
    }
  }
  
  static String getSeverityLabel(String severity, String language) {
    switch (severity.toLowerCase()) {
      case 'green':
        return language == 'mr' ? 'स्वतः दुरुस्ती करा' : 'DIY Fix';
      case 'orange':
        return language == 'mr' ? 'सावधान' : 'Caution';
      case 'red':
        return language == 'mr' ? 'मिस्त्रीकडे जा' : 'Visit Mechanic';
      default:
        return language == 'mr' ? 'स्वतः दुरुस्ती करा' : 'DIY Fix';
    }
  }
}
