import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/ticket.dart';
import '../../providers/ticket_provider.dart';
import '../chat/chat_room_screen.dart';

class TicketDetailScreen extends StatelessWidget {
  final Ticket ticket;
  const TicketDetailScreen({super.key, required this.ticket});

  // Mapeo dinámico para el color del chip de Estatus
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'abierto': 
        return Colors.orange;
      case 'en proceso': 
        return Colors.blue;
      case 'resuelto': 
      case 'cerrado':
        return Colors.green;
      default: 
        return Colors.grey;
    }
  }

  // Mapeo de colores basado en tus strings en español de prioridad
  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'alta':
      case 'crítica':
      case 'critica':
      case 'high':
        return const Color(0xFFEF4444); // Rojo UI
      case 'media':
      case 'medium':
        return const Color(0xFFF59E0B); // Naranja UI
      case 'baja':
      case 'low':
        return const Color(0xFF10B981); // Verde UI
      default:
        return const Color(0xFF3B82F6);
    }
  }

  // Traductor visual sutil para que los textos fijos de la UI coincidan con la captura
  String _translatePriority(String priority) {
    switch (priority.toLowerCase()) {
      case 'alta': return 'Alta';
      case 'critica':
      case 'crítica': return 'Critica';
      case 'media': return 'Media';
      case 'baja': return 'Baja';
      default: return priority;
    }
  }

  String _translateStatus(String status) {
    switch (status.toLowerCase()) {
      case 'abierto': return 'Abierto';
      case 'en proceso': return 'En Proceso';
      case 'resuelto': return 'Resuelto';
      case 'cerrado': return 'Cerrado';
      default: return status;
    }
  }

  // Diccionario local para traducir el string identificador al nombre formal
  String _getCategoryName(String categoryId, TicketProvider provider) {
    final Map<String, String> categoriasMapeadas = {
      'cat_basesdatos': 'Bases de Datos',
      'cat_cuentas': 'Cuentas y Accesos',
      'cat_hardware': 'Hardware y Equipos',
      'cat_mantenimiento': 'Mantenimiento Preventivo',
      'cat_redes': 'Redes y Conectividad',
      'cat_seguridad': 'Seguridad Informática',
      'cat_servidores': 'Servidores y Hosting',
      'cat_software': 'Soporte de Software',
    };

    final String key = categoryId.toLowerCase().trim();
    return categoriasMapeadas[key] ?? categoryId; 
  }

  // Formateador de fecha amigable para la línea de tiempo
  String _formatTimelineDate(DateTime? date) {
    if (date == null) return "Pendiente";
    return DateFormat("'Hoy,' hh:mm a").format(date);
  }

  @override
  Widget build(BuildContext context) {
    final ticketProvider = Provider.of<TicketProvider>(context, listen: false);
    
    final currentStatus = ticket.status.toLowerCase();

    final bool statusCreated = true; 
    final bool statusAssigned = (ticket.technicianId != null && ticket.technicianId!.trim().isNotEmpty) || 
                                 currentStatus == 'en proceso' || 
                                 currentStatus == 'resuelto' || 
                                 currentStatus == 'cerrado';
    
    final bool statusInProgress = currentStatus == 'en proceso' || 
                                  currentStatus == 'resuelto' || 
                                  currentStatus == 'cerrado';
    
    final bool statusResolved = currentStatus == 'resuelto' || currentStatus == 'cerrado';

    final Color currentStatusColor = _getStatusColor(ticket.status);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text("Ticket #REQ-2026-${ticket.serialNumber.toString().padLeft(3, '0')}"),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tarjeta Principal de Información General
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02), 
                          blurRadius: 10, 
                          offset: const Offset(0, 4)
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "#REQ-2026-${ticket.serialNumber}",
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: currentStatusColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _translateStatus(ticket.status),
                                style: TextStyle(
                                  color: currentStatusColor.withOpacity(0.9), 
                                  fontWeight: FontWeight.bold, 
                                  fontSize: 13
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text("Descripción", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13)),
                        const SizedBox(height: 6),
                        Text(
                          ticket.description, 
                          style: const TextStyle(fontSize: 15, color: Color(0xFF475569), height: 1.4)
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Categoría", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12)),
                                  const SizedBox(height: 4),
                                  Text(
                                    _getCategoryName(ticket.categoryId, ticketProvider), 
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF0F172A))
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Prioridad", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12)),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(Icons.error_outline, size: 16, color: _getPriorityColor(ticket.priority)),
                                      const SizedBox(width: 4),
                                      Text(
                                        _translatePriority(ticket.priority),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600, 
                                          fontSize: 14, 
                                          color: _getPriorityColor(ticket.priority)
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Sección de Técnico Asignado (Modificada con FutureBuilder)
                  if (ticket.technicianId != null && ticket.technicianId!.trim().isNotEmpty) ...[
                    const Text("Técnico Asignado", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF64748B), fontSize: 14)),
                    const SizedBox(height: 8),
                    FutureBuilder<String>(
                      future: ticketProvider.getUserNameById(ticket.technicianId),
                      builder: (context, snapshot) {
                        String techName = "Cargando...";
                        if (snapshot.connectionState == ConnectionState.done) {
                          techName = snapshot.data ?? "Técnico Desconocido";
                        }

                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9), 
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: Colors.blue[50],
                                child: const Icon(Icons.engineering, color: Color(0xFF1E3A8A), size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      techName,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B)),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const Text("Área de Soporte TI", style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                                  ],
                                ),
                              )
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                  ],

                  // SECCIÓN HISTORIAL DE ESTADOS
                  const Row(
                    children: [
                      Icon(Icons.history, size: 18, color: Color(0xFF475569)),
                      SizedBox(width: 8),
                      Text("Historial del estado", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  _buildStatusTimeLineTile(
                    title: "Reporte Resuelto",
                    subtitle: statusResolved ? "El problema ha sido solucionado." : "Pendiente de solución.",
                    time: statusResolved ? _formatTimelineDate(DateTime.now()) : "Pendiente",
                    isLast: false,
                    isActive: statusResolved,
                    color: Colors.green,
                  ),
                  _buildStatusTimeLineTile(
                    title: "En Proceso",
                    subtitle: statusInProgress ? "El técnico está trabajando en la revisión." : "En espera de revisión.",
                    time: statusInProgress ? _formatTimelineDate(ticket.createdAt.add(const Duration(hours: 1))) : "Pendiente",
                    isLast: false,
                    isActive: statusInProgress,
                    color: Colors.blue,
                  ),
                  _buildStatusTimeLineTile(
                    title: "Asignado al Técnico",
                    subtitle: statusAssigned 
                        ? "Ticket asignado al personal de soporte." 
                        : "Esperando asignación de técnico.",
                    time: statusAssigned ? _formatTimelineDate(ticket.createdAt.add(const Duration(minutes: 15))) : "Pendiente",
                    isLast: false,
                    isActive: statusAssigned,
                    color: Colors.orange.shade700,
                  ),
                  _buildStatusTimeLineTile(
                    title: "Ticket Creado",
                    subtitle: "Enviado exitosamente a través del Portal.",
                    time: _formatTimelineDate(ticket.createdAt),
                    isLast: true,
                    isActive: statusCreated,
                    color: Colors.grey.shade500,
                  ),

                  if (ticket.status == 'Resuelto' || ticket.status == 'Cerrado') ...[
                    const SizedBox(height: 20),
                    if (ticket.rating == null) ...[
                      const Text("Califica el servicio prestado:", style: TextStyle(fontWeight: FontWeight.bold)),
                      Row(
                        children: List.generate(5, (index) => IconButton(
                          icon: const Icon(Icons.star, color: Colors.amber),
                          onPressed: () async {
                            await ticketProvider.updateTicketStatus(ticket.id, 'Cerrado', rating: index + 1, comment: "Buen servicio.");
                            if (context.mounted) Navigator.pop(context);
                          },
                        )),
                      ),
                    ]
                  ],
                ],
              ),
            ),
          ),
          
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A8A),
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.chat),
              label: const Text("Abrir Chat de Soporte"),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatRoomScreen(ticket: ticket))),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStatusTimeLineTile({
    required String title,
    required String subtitle,
    required String time,
    required bool isLast,
    required bool isActive,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: isActive ? color : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isActive ? color : const Color(0xFFCBD5E1), 
                  width: 2
                ),
                boxShadow: isActive ? [BoxShadow(color: color.withOpacity(0.25), blurRadius: 6, spreadRadius: 1)] : null,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 55,
                color: isActive ? color.withOpacity(0.3) : const Color(0xFFE2E8F0),
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold, 
                  fontSize: 14, 
                  color: isActive ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle, 
                style: TextStyle(fontSize: 13, color: isActive ? const Color(0xFF475569) : const Color(0xFF94A3B8))
              ),
              const SizedBox(height: 4),
              Text(time, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ],
    );
  }
}