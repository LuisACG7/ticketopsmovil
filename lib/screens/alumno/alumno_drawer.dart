import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';
import 'alumno_dashboard.dart';
import 'create_ticket_screen.dart';
import 'faq_screen.dart';
import '../../../config/theme.dart';

class AlumnoDrawer extends StatelessWidget {
  final String currentRoute;

  const AlumnoDrawer({super.key, required this.currentRoute});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppTheme.primaryBlue),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: user?.avatarUrl ?? '',
                  placeholder: (context, url) => const Icon(Icons.person, size: 40, color: Colors.grey),
                  errorWidget: (context, url, error) => const Icon(Icons.person, size: 40, color: Colors.grey),
                  fit: BoxFit.cover,
                  width: 72,
                  height: 72,
                ),
              ),
            ),
            accountName: Text(
              user?.name ?? 'Usuario Lince',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            accountEmail: Text(
              user?.email ?? '',
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard, color: AppTheme.primaryBlue),
            title: const Text("Inicio (Dashboard)"),
            selected: currentRoute == 'dashboard',
            selectedTileColor: AppTheme.primaryBlue.withOpacity(0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentRoute != 'dashboard') {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AlumnoDashboard()));
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_circle, color: AppTheme.primaryBlue),
            title: const Text("Nuevo Ticket"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateTicketScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.help_center, color: AppTheme.primaryBlue),
            title: const Text("Preguntas Frecuentes (FAQ)"),
            selected: currentRoute == 'faq',
            selectedTileColor: AppTheme.primaryBlue.withOpacity(0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentRoute != 'faq') {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const FaqScreen()));
              }
            },
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text("Cerrar Sesión", style: TextStyle(color: Colors.redAccent)),
            onTap: () async {
              await authProvider.signOut();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}