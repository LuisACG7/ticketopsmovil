import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart'; 

class MenuLateral extends StatelessWidget {
  final String rutaActual;

  const MenuLateral({super.key, required this.rutaActual});

  // Función auxiliar para obtener las iniciales del nombre si no hay foto
  String _getIniciales(String name) {
    if (name.isEmpty) return "ST";
    List<String> palabras = name.trim().split(' ');
    if (palabras.length > 1) {
      return "${palabras[0][0]}${palabras[1][0]}".toUpperCase();
    }
    return palabras[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    // Escuchamos el estado del AuthProvider de manera reactiva
    final authProvider = Provider.of<AuthProvider>(context);
    final usuario = authProvider.currentUser;

    // Valores por defecto o dinámicos del perfil
    final String nombreMostrar = usuario?.name ?? "Cargando...";
    final String correoMostrar = usuario?.email ?? "soporte@celaya.tecnm.mx";
    final String? avatarUrl = usuario?.avatarUrl;

    return Drawer(
      child: Container(
        color: const Color(0xFF0F3A5F), // El tono azul marino profundo exacto institucional
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- HEADER DEL MENU: INFORMACIÓN DE PERFIL ---
            Padding(
              padding: const EdgeInsets.only(top: 60.0, left: 24.0, right: 24.0, bottom: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Avatar circular reactivo (Foto de Google o Iniciales)
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 25,
                          backgroundColor: const Color(0xFF3B82F6), // Fondo azul brillante
                          backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty
                              ? NetworkImage(avatarUrl)
                              : null,
                          child: avatarUrl == null || avatarUrl.isEmpty
                              ? Text(
                                  _getIniciales(nombreMostrar),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                )
                              : null,
                        ),
                      ),
                      // Escudo protector indicador del rol de soporte
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.3)),
                        ),
                        child: const Icon(
                          Icons.gpp_good_outlined, 
                          color: Color(0xFF60A5FA), 
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Nombre dinámico del usuario
                  Text(
                    nombreMostrar,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Correo dinámico del usuario
                  Text(
                    correoMostrar,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Línea divisoria superior sutil
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Divider(color: Colors.white.withOpacity(0.1), height: 1),
            ),
            const SizedBox(height: 24),

            // --- LISTA DE OPCIONES DE NAVEGACIÓN ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  _buildMenuItem(
                    context: context,
                    icon: Icons.dashboard_customize_outlined,
                    title: "Dashboard",
                    route: '/dashboard',
                    isActive: rutaActual == '/dashboard',
                  ),
                  const SizedBox(height: 8),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.confirmation_number_outlined,
                    title: "Tickets Asignados",
                    route: '/tickets-asignados',
                    isActive: rutaActual == '/tickets-asignados',
                  ),
                  const SizedBox(height: 8),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.chat_bubble_outline_rounded,
                    title: "Mensajes / Chats",
                    route: '/chats',
                    isActive: rutaActual == '/chats',
                  ),
                ],
              ),
            ),

            // --- ESTRUCTURA DE CIERRE DE SESIÓN EXACTA DEL USUARIO NORMAL ---
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text(
                "Cerrar Sesión", 
                style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600)
              ),
              onTap: () async {
                // 1. Cierra el drawer primero
                Navigator.pop(context);

                // 2. Ejecuta el signOut asíncrono desde tu AuthProvider
                await authProvider.signOut();
                
                // 3. Destruye el stack hacia la pantalla de Login usando tu estructura exacta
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
      ),
    );
  }

  // Creador de los botones de menú con el estilo dinámico según el foco activo
  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String route,
    required bool isActive,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isActive ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(16), 
      ),
      child: ListTile(
        onTap: () {
          Navigator.pop(context);
          if (!isActive) {
            Navigator.pushReplacementNamed(context, route);
          }
        },
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Icon(
          icon,
          color: isActive ? const Color(0xFF0F3A5F) : Colors.white.withOpacity(0.8),
          size: 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isActive ? const Color(0xFF0F3A5F) : Colors.white,
            fontSize: 14,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}