import 'package:cloud_firestore/cloud_firestore.dart';

class Comment {
  final String id;
  final String ticketId;
  final String userId;
  final String userName; // Guardado directo para evitar consultas lentas
  final String userRole; // Para diferenciar entre Alumno, Soporte o Admin
  final String message;
  final List<String> attachments; // Lista de URLs de Firebase Storage
  final DateTime createdAt;

  Comment({
    required this.id,
    required this.ticketId,
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.message,
    required this.attachments,
    required this.createdAt,
  });

  factory Comment.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Comment(
      id: doc.id,
      ticketId: data['ticket_id'] ?? '',
      userId: data['user_id'] ?? '',
      userName: data['user_name'] ?? 'Usuario',
      userRole: data['user_role'] ?? 'Alumno',
      message: data['message'] ?? '',
      attachments: List<String>.from(data['attachments'] ?? []),
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ticket_id': ticketId,
      'user_id': userId,
      'user_name': userName,
      'user_role': userRole,
      'message': message,
      'attachments': attachments,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }
}