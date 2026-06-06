import 'package:cloud_firestore/cloud_firestore.dart';

class Ticket {
  final String id;
  final int serialNumber;
  final String title;
  final String description;
  final String status; // 'Abierto', 'En proceso', 'Resuelto', 'Cerrado'
  final String priority; // 'Baja', 'Media', 'Alta', 'Crítica'
  final String categoryId;
  final String userId;
  final String? technicianId; // Aquí viaja el ID del documento del usuario con rol Soporte
  final String? location;
  final String? evidenceUrl;
  final int? rating;
  final String? feedbackComment;
  final DateTime createdAt;

  Ticket({
    required this.id,
    required this.serialNumber,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.categoryId,
    required this.userId,
    this.technicianId,
    this.location,
    this.evidenceUrl,
    this.rating,
    this.feedbackComment,
    required this.createdAt,
  });

  factory Ticket.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Ticket(
      id: doc.id,
      serialNumber: data['serial_number'] ?? 0,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      status: data['status'] ?? 'Abierto',
      priority: data['priority'] ?? 'Media',
      categoryId: data['category_id'] ?? '',
      userId: data['user_id'] ?? '',
      technicianId: data['technician_id'], // El ID único del documento de soporte
      location: data['location'],
      evidenceUrl: data['evidence_url'],
      rating: data['rating'],
      feedbackComment: data['feedback_comment'],
      createdAt: data['created_at'] != null 
          ? (data['created_at'] as Timestamp).toDate() 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'serial_number': serialNumber,
      'title': title,
      'description': description,
      'status': status,
      'priority': priority,
      'category_id': categoryId,
      'user_id': userId,
      'technician_id': technicianId,
      'location': location,
      'evidence_url': evidenceUrl,
      'rating': rating,
      'feedback_comment': feedbackComment,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }
}