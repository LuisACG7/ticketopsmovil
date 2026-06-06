import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'config/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/ticket_provider.dart';
import 'providers/chat_provider.dart';
import 'services/fcm_service.dart';
import 'services/database_seed.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/auth/login_screen.dart'; // Importante para redirección manual si es necesario

// --- IMPORTS PARA LAS SECCIONES DE DASHBOARD ---
import 'screens/soporte/soporte_dashboard.dart';
import 'screens/soporte/tickets_asignados_screen.dart';
import 'screens/soporte/chats_screen.dart'; 
// Si manejas una pantalla específica para Alumno, asegúrate de importarla aquí:
// import 'screens/alumno/alumno_dashboard.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  // Inicializamos permisos y configuraciones iniciales del servicio local de notificaciones
  final fcmService = FCMService();
  await fcmService.initialize();

  await DatabaseSeed.seedDatabaseIfNeeded();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TicketProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
      ],
      child: const TecNMSoporteApp(),
    ),
  );
}

class TecNMSoporteApp extends StatelessWidget {
  const TecNMSoporteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Soporte TecNM Celaya',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      
      // CAMBIO CLAVE: El home ahora apunta a nuestro validador inteligente de sesión
      home: const AuthWrapper(),
      
      // LÍNEA CLAVE REQUERIDA: Permite lanzar los SnackBars y Alertas sobre cualquier ruta
      navigatorKey: FCMService.navigatorKey, 
      
      routes: {
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const SoporteDashboard(),
        '/tickets-asignados': (context) => const TicketsAsignadosScreen(),
        '/chats': (context) => const ChatsScreen(), 
      },
    );
  }
}

/// --- WIDGET ENCARGADO DE LA REDIRECCIÓN Y ACTIVACIÓN DEL AUDIO DE NOTIFICACIONES ---
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    // 1. Mientras la aplicación comprueba si hay sesión guardada en Firestore / FirebaseAuth
    if (authProvider.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
          ),
        ),
      );
    }

    final user = authProvider.currentUser;

    // 2. Si el usuario ya está logueado de forma automática (Sesión Activa)
    if (user != null) {
      // PUNTO MÁS IMPORTANTE: Activamos la escucha aquí en el arranque de la app.
      // Usamos 'user.id' que es la propiedad compatible detectada en tu modelo UserProfile.
      FCMService().startListening(user.id, user.role);

      // Redirección directa por Rol sin pasar por Login ni Onboarding
      if (user.role == 'Soporte' || user.role == 'Admin') {
        return const SoporteDashboard();
      } else {
        // Retorna la vista correspondiente a tus Alumnos/Usuarios regulares
        // Reemplaza con tu widget real si tiene un nombre distinto
        return const Scaffold(body: Center(child: Text("Panel de Alumno"))); 
      }
    }

    // 3. Si no hay sesión guardada, el usuario es nuevo o cerró sesión; va al Onboarding
    return const OnboardingScreen();
  }
}