import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/ticket.dart';
import '../models/category.dart'; 
import '../services/fcm_service.dart';

class TicketProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FCMService _fcmService = FCMService(); // Instancia interna para detonar las alertas
  
  List<Ticket> _tickets = [];
  List<Category> _categories = []; 
  List<Map<String, String>> _tecnicosSoporte = []; 
  bool _isLoading = false;

  List<Ticket> get tickets => _tickets;
  List<Category> get categories => _categories; 
  List<Map<String, String>> get tecnicosSoporte => _tecnicosSoporte; 
  bool get isLoading => _isLoading;

  // Método auxiliar interno para recuperar el creador de un ticket antes de notificarle
  Future<String?> _getTicketUserId(String ticketId) async {
    try {
      final doc = await _firestore.collection('tickets').doc(ticketId).get();
      if (doc.exists && doc.data() != null) {
        return doc.data()!['user_id'] as String?;
      }
    } catch (e) {
      debugPrint("Error interno obteniendo user_id: $e");
    }
    return null;
  }

  void listenTecnicosSoporte() {
    _firestore.collection('profiles')
        .where('role', isEqualTo: 'Soporte')
        .snapshots()
        .listen((snapshot) {
      _tecnicosSoporte = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'nombre': (data['name'] ?? 'Técnico sin nombre').toString(),
        };
      }).toList();
      notifyListeners();
    });
  }

  void listenCategories() {
    _firestore.collection('categories')
        .where('is_active', isEqualTo: true) 
        .snapshots()
        .listen((snapshot) {
      _categories = snapshot.docs.map((doc) => Category.fromFirestore(doc)).toList();
      notifyListeners();
    });
  }

  void listenAllTickets() {
    _firestore.collection('tickets')
        .orderBy('created_at', descending: true)
        .snapshots()
        .listen((snapshot) {
      _tickets = snapshot.docs.map((doc) => Ticket.fromFirestore(doc)).toList();
      notifyListeners();
    });
  }

  void listenUserTickets(String userId) {
    _firestore.collection('tickets')
        .where('user_id', isEqualTo: userId)
        .snapshots()
        .listen((snapshot) {
      _tickets = snapshot.docs.map((doc) => Ticket.fromFirestore(doc)).toList();
      notifyListeners();
    });
  }

  Future<void> createTicket({
    required String title,
    required String description,
    required String categoryId,
    required String priority, 
    required String userId,
    String? location,
    File? evidenceFile,
  }) async {
    _isLoading = true;
    notifyListeners();

    String? downloadUrl;
    if (evidenceFile != null) {
      final ref = _storage.ref().child('ticket_evidences/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(evidenceFile);
      downloadUrl = await ref.getDownloadURL();
    }

    QuerySnapshot snapshot = await _firestore.collection('tickets').get();
    int newSerial = snapshot.size + 1;

    final newTicket = Ticket(
      id: '',
      serialNumber: newSerial,
      title: title,
      description: description,
      status: 'Abierto',
      priority: priority, 
      categoryId: categoryId,
      userId: userId,
      location: location,
      evidenceUrl: downloadUrl,
      createdAt: DateTime.now(),
    );

    await _firestore.collection('tickets').add(newTicket.toMap());
    _isLoading = false;
    notifyListeners();

    // NOTIFICACIÓN: Se guarda el aviso local para el canal global de soporte técnico
    await _fcmService.sendLocalNotification(
      targetUserId: 'soporte',
      title: '🚨 Nuevo Ticket #REQ-$newSerial',
      body: 'Prioridad $priority: "$title"',
    );
  }

  Future<void> updateTicketStatus(String ticketId, String newStatus, {int? rating, String? comment}) async {
    // 1. Buscamos al usuario de forma interna sin pedírselo a la vista
    final ticketUserId = await _getTicketUserId(ticketId);

    Map<String, dynamic> updates = {
      'status': newStatus,
      'updated_at': Timestamp.now(),
    };
    if (rating != null) updates['rating'] = rating;
    if (comment != null) updates['feedback_comment'] = comment;

    await _firestore.collection('tickets').doc(ticketId).update(updates);

    // 2. Si hallamos al usuario, le notificamos el cambio general de estado
    if (ticketUserId != null) {
      await _fcmService.sendLocalNotification(
        targetUserId: ticketUserId,
        title: '🔄 Estado Actualizado',
        body: 'Tu ticket ha cambiado al estado: $newStatus',
      );
    }
  }

  Future<void> assignTechnician(String ticketId, String technicianId) async {
    try {
      // 1. Recuperamos al usuario de forma interna para no romper tus vistas
      final ticketUserId = await _getTicketUserId(ticketId);

      await _firestore.collection('tickets').doc(ticketId).update({
        'technician_id': technicianId, 
        'status': 'En proceso',
      });

      // 2. Le mandamos su respectiva alerta privada
      if (ticketUserId != null) {
        await _fcmService.sendLocalNotification(
          targetUserId: ticketUserId,
          title: '🛠️ Técnico Asignado',
          body: 'Tu reporte ha sido aceptado y se encuentra en estado "En proceso".',
        );
      }
    } catch (e) {
      debugPrint("Error al reasignar técnico: $e");
      rethrow;
    }
  }

  // --- MÉTODOS DE FLUJO OPERATIVO PARA SOPORTE CON BÚSQUEDA INTERNA ---

  /// Marca un ticket como "Resuelto" desde la vista de control de soporte
  Future<void> resolverTicket(String ticketId) async {
    try {
      final ticketUserId = await _getTicketUserId(ticketId);

      await _firestore.collection('tickets').doc(ticketId).update({
        'status': 'Resuelto',
        'resolved_at': Timestamp.now(),
      });

      if (ticketUserId != null) {
        await _fcmService.sendLocalNotification(
          targetUserId: ticketUserId,
          title: '✅ Ticket Resuelto',
          body: 'El equipo de soporte indica que tu problema ha sido solucionado.',
        );
      }
    } catch (e) {
      debugPrint("Error al resolver ticket: $e");
      rethrow;
    }
  }

  /// Reabre un ticket regresando su estado a "En proceso"
  Future<void> reabrirTicket(String ticketId) async {
    try {
      final ticketUserId = await _getTicketUserId(ticketId);

      await _firestore.collection('tickets').doc(ticketId).update({
        'status': 'En proceso',
        'reopened_at': Timestamp.now(),
      });

      if (ticketUserId != null) {
        await _fcmService.sendLocalNotification(
          targetUserId: ticketUserId,
          title: '⚠️ Solicitud Reabierta',
          body: 'Tu ticket ha regresado al estado "En proceso" para revisiones extra.',
        );
      }
    } catch (e) {
      debugPrint("Error al reabrir ticket: $e");
      rethrow;
    }
  }

  /// Cierra definitivamente el caso cancelando interacciones futuras
  Future<void> cerrarTicketDefinitivamente(String ticketId) async {
    try {
      final ticketUserId = await _getTicketUserId(ticketId);

      await _firestore.collection('tickets').doc(ticketId).update({
        'status': 'Cerrado',
        'closed_at': Timestamp.now(),
      });

      if (ticketUserId != null) {
        await _fcmService.sendLocalNotification(
          targetUserId: ticketUserId,
          title: '📦 Ticket Cerrado',
          body: 'El flujo operativo ha concluido y el ticket se archivó definitivamente.',
        );
      }
    } catch (e) {
      debugPrint("Error al cerrar ticket definitivamente: $e");
      rethrow;
    }
  }

  Future<String> getUserNameById(String? uid) async {
    if (uid == null || uid.trim().isEmpty) return "No asignado";
    try {
      final doc = await FirebaseFirestore.instance.collection('profiles').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return doc.data()!['name'] ?? "Técnico sin nombre";
      }
      return "Técnico no encontrado";
    } catch (e) {
      return "Error al cargar nombre";
    }
  }
}