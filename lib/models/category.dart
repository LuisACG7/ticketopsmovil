import 'package:cloud_firestore/cloud_firestore.dart';

class Category {
  final String id;
  final String name;
  final String description;
  final String? iconName; // Para renderizar iconos dinámicos en la UI si lo deseas
  final bool isActive;

  Category({
    required this.id,
    required this.name,
    required this.description,
    this.iconName,
    required this.isActive,
  });

  // Mapeo desde los documentos de Firestore
  factory Category.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Category(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      iconName: data['icon_name'],
      isActive: data['is_active'] ?? true,
    );
  }

  // Conversión a Map para inserciones o actualizaciones (fines administrativos)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'icon_name': iconName,
      'is_active': isActive,
    };
  }
}