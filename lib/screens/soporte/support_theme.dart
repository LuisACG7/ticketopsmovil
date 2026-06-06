import 'package:flutter/material.dart';

class SupportTheme {
  static const Color primaryBlue = Color(0xFF0F2C59);
  static const Color bgCanvas = Color(0xFFF8F9FA);

  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'resuelto':
      case 'activo':
        return const Color(0xFFE8F5E9);
      case 'en proceso':
      case 'in progress':
        return const Color(0xFFE8EAF6);
      case 'por atender':
        return const Color(0xFFFFEBEE);
      case 'cerrado':
        return const Color(0xFFECEFF1);
      default:
        return const Color(0xFFFFF8E1);
    }
  }

  static Color getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'resuelto':
      case 'activo':
        return const Color(0xFF2E7D32);
      case 'en proceso':
      case 'in progress':
        return const Color(0xFF3F51B5);
      case 'por atender':
        return const Color(0xFFC62828);
      case 'cerrado':
        return const Color(0xFF455A64);
      default:
        return const Color(0xFFF57F17);
    }
  }

  static Color getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'alta':
      case 'high':
        return const Color(0xFFFFF3E0);
      case 'baja':
      case 'low':
        return const Color(0xFFF5F5F5);
      default:
        return const Color(0xFFF3E5F5); // Medios de comunicación
    }
  }

  static Color getPriorityTextColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'alta':
      case 'high':
        return const Color(0xFFE65100);
      case 'baja':
      case 'low':
        return const Color(0xFF616161);
      default:
        return const Color(0xFF7B1FA2);
    }
  }

  static Widget buildBadge({required String text, required Color bg, required Color textColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}