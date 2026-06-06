import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/ticket_provider.dart';
import '../../providers/auth_provider.dart'; // <--- Importamos el AuthProvider para saber el ID del técnico
import 'menu_lateral.dart';

class SoporteDashboard extends StatefulWidget {
  const SoporteDashboard({super.key});

  @override
  State<SoporteDashboard> createState() => _SoporteDashboardState();
}

class _SoporteDashboardState extends State<SoporteDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<TicketProvider>(context, listen: false).listenAllTickets();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // 1. Obtenemos el ID del técnico que tiene la sesión activa
    final authProvider = Provider.of<AuthProvider>(context);
    final idTecnicoLogueado = authProvider.currentUser?.id ?? '';

    // 2. Obtenemos el listado global de tickets del TicketProvider
    final ticketProvider = Provider.of<TicketProvider>(context);
    final tickets = ticketProvider.tickets;

    // --- FILTRADO CORREGIDO Y DINÁMICO DE MÉTRICAS ---
    
    // Mis Asignados: Tickets asignados a mí que actualmente están en desarrollo/proceso
    final misAsignados = tickets.where((t) => 
      t.technicianId == idTecnicoLogueado && 
      t.status.toLowerCase() == 'en proceso'
    ).length;

    // Por Atender: Tickets globales del TecNM en Celaya que siguen totalmente libres y abiertos
    final porAtender = tickets.where((t) => 
      t.status.toLowerCase() == 'abierto' && 
      (t.technicianId == null || t.technicianId!.isEmpty)
    ).length;

    // En Proceso General (Opcional si quieres ver tus propios procesos, mapeado a tus asignados)
    final enProceso = tickets.where((t) => 
      t.technicianId == idTecnicoLogueado && 
      t.status.toLowerCase() == 'en proceso'
    ).length;

    // Mis Solucionados: Historial de incidencias resueltas o cerradas por mí
    final misSolucionados = tickets.where((t) => 
      t.technicianId == idTecnicoLogueado && 
      (t.status.toLowerCase() == 'resuelto' || t.status.toLowerCase() == 'cerrado')
    ).length;

    // --- FILTRADO PARA LA BANDEJA DE CASOS RECIENTES ---
    // Filtramos la lista para que el técnico visualice únicamente las incidencias que le corresponden
    final ticketsVisibles = tickets.where((t) => t.technicianId == idTecnicoLogueado).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Mi Panel de Control de Soporte", 
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0F172A), 
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: const MenuLateral(rutaActual: '/dashboard'),
      backgroundColor: const Color(0xFFF8FAFC), 
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Revisión y seguimiento personalizado de tus incidencias y chats activos con alumnos.",
                style: TextStyle(color: Color(0xFF64748B), fontSize: 14, fontWeight: FontWeight.w400),
              ),
              const SizedBox(height: 24),

              // --- SECCIÓN DE METRICAS (RESPONSIVAS Y PROTEGIDAS) ---
              LayoutBuilder(
                builder: (context, constraints) {
                  final esPantallaAncha = constraints.maxWidth > 850;
                  int crossAxisCount = esPantallaAncha ? 4 : 2;
                  
                  double aspectRatio = esPantallaAncha 
                      ? (constraints.maxWidth / (crossAxisCount * 130)) 
                      : (constraints.maxWidth / (crossAxisCount * 180));

                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: aspectRatio > 0.5 ? aspectRatio : 1.0,
                    children: [
                      _buildMetricCard("MIS ASIGNADOS", misAsignados.toString(), Colors.blue, Icons.confirmation_number_outlined),
                      _buildMetricCard("POR ATENDER", porAtender.toString(), Colors.amber, Icons.warning_amber_rounded),
                      _buildMetricCard("EN PROCESO", enProceso.toString(), Colors.indigo, Icons.access_time),
                      _buildMetricCard("MIS SOLUCIONADOS", misSolucionados.toString(), Colors.green, Icons.check_circle_outline),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),

              // --- BANDEJA DE CASOS RECIENTES (TABLA ADAPTATIVA) ---
              Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
                ),
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Text(
                              "BANDEJA DE MIS CASOS Y CHATS RECIENTES",
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E293B), letterSpacing: 0.5),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            child: const Text("Casos Propios", style: TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w500)),
                          )
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(color: Color(0xFFE2E8F0), height: 1),
                      ticketsVisibles.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 40),
                              child: Center(child: Text("Sin incidencias activas asignadas.", style: TextStyle(color: Color(0xFF94A3B8)))),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: ticketsVisibles.length,
                              separatorBuilder: (_, __) => const Divider(color: Color(0xFFF1F5F9), height: 1),
                              itemBuilder: (context, i) {
                                final ticket = ticketsVisibles[i];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                                  child: LayoutBuilder(
                                    builder: (context, box) {
                                      if (box.maxWidth > 720) {
                                        // --- MODO WEB / DESKTOP ---
                                        return Row(
                                          children: [
                                            SizedBox(
                                              width: 70,
                                              child: Text("#${ticket.serialNumber}", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569), fontSize: 13)),
                                            ),
                                            Expanded(
                                              flex: 4,
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    ticket.title, 
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1E293B), fontSize: 14),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(ticket.location ?? "Ubicación no especificada", style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            SizedBox(width: 100, child: Center(child: _buildBadge(ticket.priority, _getPriorityColor(ticket.priority)))),
                                            const SizedBox(width: 8),
                                            SizedBox(width: 110, child: Center(child: _buildBadge(ticket.status, _getStatusColor(ticket.status)))),
                                            const SizedBox(width: 8),
                                            SizedBox(
                                              width: 110,
                                              child: Align(
                                                alignment: Alignment.centerRight,
                                                child: TextButton(
                                                  onPressed: () => _irAAsignacionOChat(context, ticket.id),
                                                  style: TextButton.styleFrom(foregroundColor: const Color(0xFF2563EB)),
                                                  child: const Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Text("Ver Chat ", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)), 
                                                      Icon(Icons.arrow_forward, size: 14)
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            )
                                          ],
                                        );
                                      } else {
                                        // --- MODO MÓVIL ---
                                        return ListTile(
                                          contentPadding: EdgeInsets.zero,
                                          title: Text(
                                            "#${ticket.serialNumber} - ${ticket.title}", 
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                                          ),
                                          subtitle: Padding(
                                            padding: const EdgeInsets.only(top: 8.0),
                                            child: Wrap(
                                              spacing: 8,
                                              runSpacing: 4,
                                              children: [
                                                _buildBadge(ticket.priority, _getPriorityColor(ticket.priority)),
                                                _buildBadge(ticket.status, _getStatusColor(ticket.status)),
                                              ],
                                            ),
                                          ),
                                          trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF2563EB)),
                                          onTap: () => _irAAsignacionOChat(context, ticket.id),
                                        );
                                      }
                                    },
                                  ),
                                );
                              },
                            ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _irAAsignacionOChat(BuildContext context, String ticketId) {
    Navigator.of(context).pushNamed(
      '/admin-assign', 
      arguments: ticketId,
    );
  }

  Widget _buildMetricCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title, 
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8), letterSpacing: 0.5),
                ),
                const SizedBox(height: 4),
                Text(
                  value, 
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(6)),
            child: Icon(icon, color: color, size: 18),
          )
        ],
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1), 
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.3),
      ),
    );
  }

  Color _getPriorityColor(String p) {
    switch (p.toLowerCase()) {
      case 'crítica':
      case 'alta': 
        return Colors.red.shade600;
      case 'baja': 
        return Colors.blueGrey.shade600;
      default: 
        return Colors.orange.shade600;
    }
  }

  Color _getStatusColor(String s) {
    switch (s.toLowerCase()) {
      case 'resuelto': 
        return Colors.green.shade600;
      case 'cerrado': 
        return Colors.grey.shade600;
      case 'en proceso': 
        return Colors.indigo.shade600;
      default: 
        return Colors.blue.shade600;
    }
  }
}