import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String role; // 'Usuario', 'Soporte', 'Admin'
  final String? career;
  final String? department;
  final String? avatarUrl;
  final bool isActive;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.career,
    this.department,
    this.avatarUrl,
    required this.isActive,
  });

  // NUEVO: Factory específico para mapear directamente desde un DocumentSnapshot de Firebase
  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>? ?? {};
    return UserProfile(
      id: doc.id,
      name: map['name'] ?? 'Usuario Nuevo',
      email: map['email'] ?? '',
      role: map['role'] ?? 'Usuario',
      career: map['career'],
      department: map['department'],
      avatarUrl: map['avatarUrl'],
      isActive: map['isActive'] ?? true,
    );
  }

  // Mantiene compatibilidad con mapas estándar de Dart
  factory UserProfile.fromMap(Map<String, dynamic> map, String documentId) {
    return UserProfile(
      id: documentId,
      name: map['name'] ?? 'Usuario Nuevo',
      email: map['email'] ?? '',
      role: map['role'] ?? 'Usuario',
      career: map['career'],
      department: map['department'],
      avatarUrl: map['avatarUrl'],
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'career': career,
      'department': department,
      'avatarUrl': avatarUrl,
      'isActive': isActive,
    };
  }
}