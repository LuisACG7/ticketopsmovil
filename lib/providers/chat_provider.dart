import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/comment.dart';
import '../models/user_profile.dart';

class ChatProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  bool _isUploading = false;

  bool get isUploading => _isUploading;

  Stream<List<Comment>> getMessageStream(String ticketId) {
    return _firestore.collection('comments')
        .where('ticket_id', isEqualTo: ticketId)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Comment.fromFirestore(doc)).toList());
  }

  Future<void> sendMessage({
    required String ticketId,
    required UserProfile user,
    required String message,
    List<String> attachmentUrls = const [],
  }) async {
    final chatMessage = {
      'ticket_id': ticketId,
      'user_id': user.id,
      'user_name': user.name,
      'user_role': user.role, 
      'message': message,
      'attachments': attachmentUrls,
      'created_at': FieldValue.serverTimestamp(),
    };
    
    await _firestore.collection('comments').add(chatMessage);
  }

  Future<String?> uploadChatAttachment(String ticketId, File file, String fileName) async {
    _isUploading = true;
    notifyListeners();

    try {
      final Reference ref = _storage
          .ref()
          .child('tickets')
          .child(ticketId)
          .child('chat_media')
          .child('${DateTime.now().millisecondsSinceEpoch}_$fileName');

      final UploadTask uploadTask = ref.putFile(file);
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      _isUploading = false;
      notifyListeners();
      return downloadUrl;
    } catch (e) {
      if (kDebugMode) print("Error al subir archivo a Firebase: $e");
      _isUploading = false;
      notifyListeners();
      return null;
    }
  }
}