import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/ticket_provider.dart';
import 'menu_lateral.dart';
import 'soporte_ticket_detail_screen.dart'; 

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ticketProvider = Provider.of<TicketProvider>(context);
    
    // --- FILTRADO 1: CHATS ACTIVOS ---
    // Incluimos también los "resueltos" ya que el personal de soporte o el alumno aún pueden interactuar antes del archivo definitivo.
    final ticketsActivos = ticketProvider.tickets.where((t) {
      final estado = t.status.toLowerCase().trim();
      return estado == 'abierto' || estado == 'en proceso' || estado == 'asignado' || estado == 'resuelto';
    }).toList();

    // --- FILTRADO 2: HISTORIAL DE CHATS (CERRADOS) ---
    // Mantenemos al alcance los tickets que ya concluyeron para poder consultar su detalle o logs de chat.
    final ticketsCerrados = ticketProvider.tickets.where((t) {
      final estado = t.status.toLowerCase().trim();
      return estado == 'cerrado';
    }).toList();

    return DefaultTabController(
      length: 2, // Dos pestañas: Activos e Historial
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: const Text(
            "Bandeja de Chats",
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white),
          ),
          backgroundColor: const Color(0xFF0F172A),
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Color(0xFF94A3B8),
            indicatorColor: Color(0xFF38BDF8), // Un azul cielo vibrante para resaltar la selección
            indicatorWeight: 3,
            tabs: [
              Tab(text: "Conversaciones Activas", icon: Icon(Icons.chat_bubble_outline_rounded, size: 20)),
              Tab(text: "Historial (Cerrados)", icon: Icon(Icons.archive_outlined, size: 20)),
            ],
          ),
        ),
        drawer: const MenuLateral(rutaActual: '/chats'),
        body: SafeArea(
          child: TabBarView(
            children: [
              // Vista de Chats Activos
              _buildChatList(
                context, 
                ticketsActivos, 
                "Canales de comunicación directa activos con la comunidad.",
                "No hay conversaciones activas"
              ),
              // Vista de Historial / Cerrados
              _buildChatList(
                context, 
                ticketsCerrados, 
                "Consulta de reportes solucionados y archivados definitivamente.",
                "El historial está vacío"
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET ENCARGADO DE GENERAR LA LISTA DE FORMA DINÁMICA ---
  Widget _buildChatList(BuildContext context, List<dynamic> listaTickets, String descripcion, String textoVacio) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            descripcion,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: listaTickets.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.forum_outlined, size: 50, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text(
                          textoVacio, 
                          style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w500)
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: listaTickets.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final ticket = listaTickets[index];
                      return Card(
                        color: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: _getPriorityColor(ticket.priority).withOpacity(0.1),
                            child: Icon(Icons.chat_bubble, color: _getPriorityColor(ticket.priority), size: 20),
                          ),
                          title: Text(
                            ticket.title,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF1E293B)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              "Folio: #REQ-2026-${ticket.serialNumber.toString().padLeft(3, '0')} • Estado: ${ticket.status}",
                              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                            ),
                          ),
                          trailing: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.chevron_right, color: Color(0xFF475569)),
                          ),
                          onTap: () {
                            // Al pulsar, se navega tranquilamente a la pantalla de detalle del ticket
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SoporteTicketDetailScreen(ticket: ticket),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(String p) {
    switch (p.toLowerCase().trim()) {
      case 'alta':
      case 'crítica':
        return Colors.red.shade600;
      case 'baja':
        return Colors.blueGrey.shade600;
      default:
        return Colors.orange.shade600;
    }
  }
}