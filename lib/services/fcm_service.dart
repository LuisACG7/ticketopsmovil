import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class FCMService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Plugin para controlar los sonidos y alertas nativas del sistema
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin = FlutterLocalNotificationsPlugin();

  // Llave global necesaria en el MaterialApp para mostrar SnackBars sin importar la pantalla
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  // Definición del canal de alta importancia para Android (Requerido para que SUENE)
  final AndroidNotificationChannel _channel = const AndroidNotificationChannel(
    'high_importance_channel', // id
    'Notificaciones de Soporte Lince', // title
    description: 'Este canal se usa para alertas importantes con sonido.', // description
    importance: Importance.max, // Máxima importancia para que flote y suene
    playSound: true,
  );

  /// Inicializa los permisos de Firebase y configura el canal de sonido en Android
  Future<void> initialize() async {
    // 1. Solicitar permisos al sistema operativo
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // 2. Configurar Ajustes de Inicialización para Notificaciones Locales
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher'); // Usa el icono por defecto de tu app

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    // CORRECCIÓN V20: Se usa el parámetro nombrado 'settings'
    await _localNotificationsPlugin.initialize(settings: initializationSettings);

    // 3. Crear el canal en Android de forma interna
    await _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  /// Dispara el sonido nativo del dispositivo junto a la alerta
  Future<void> triggerSystemSoundAndNotification(String title, String body) async {
    // CORRECCIÓN V20: Todos los parámetros ahora son nombrados obligatoriamente
    await _localNotificationsPlugin.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000, // ID único para la notificación
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }

  /// Registra una nueva notificación en la base de datos Firestore.
  Future<void> sendLocalNotification({
    required String targetUserId, 
    required String title,
    required String body,
  }) async {
    try {
      await _firestore.collection('notificaciones').add({
        'target_user_id': targetUserId,
        'title': title,
        'body': body,
        'created_at': FieldValue.serverTimestamp(),
      });
      debugPrint("Registro de notificación creado en Firestore con éxito.");
    } catch (e) {
      debugPrint("Error al registrar notificación: $e");
    }
  }

  /// Inicia la escucha en tiempo real de las notificaciones filtrando por el usuario logueado.
  void startListening(String currentUserId, String currentRole) {
    _firestore
        .collection('notificaciones')
        .orderBy('created_at', descending: true)
        .limit(1)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        final timestamp = data['created_at'] as Timestamp?;
        
        // Evitamos disparar alertas de registros históricos creados hace más de 5 segundos
        if (timestamp != null && DateTime.now().difference(timestamp.toDate()).inSeconds < 5) {
          final target = data['target_user_id'] ?? '';
          final title = data['title'] ?? '';
          final body = data['body'] ?? '';

          // FILTRO CLAVE: Evalúa si va dirigida al usuario actual o a su rol de soporte
          if ((target == 'soporte' && currentRole == 'Soporte') || target == currentUserId) {
            
            // 1. EJECUTAR SONIDO Y ALERTA DE SISTEMA (Sonará en cualquier pantalla)
            triggerSystemSoundAndNotification(title, body);

            // 2. MOSTRAR VISUALMENTE EL SNACKBAR AZUL EN LA APP
            final context = navigatorKey.currentContext;
            if (context != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: const Color(0xFF1E3A8A), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  content: Row(
                    children: [
                      const Icon(Icons.notifications_active, color: Colors.white),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title, 
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            Text(
                              body, 
                              style: const TextStyle(fontSize: 12, color: Colors.white70), 
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  duration: const Duration(seconds: 4),
                ),
              );
            }
          }
        }
      }
    });
  }
}