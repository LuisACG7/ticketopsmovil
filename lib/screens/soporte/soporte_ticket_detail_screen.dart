import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/ticket.dart';
import '../../providers/ticket_provider.dart';
import '../chat/chat_room_screen.dart';

class SoporteTicketDetailScreen extends StatefulWidget {
  final Ticket ticket;

  const SoporteTicketDetailScreen({super.key, required this.ticket});

  @override
  State<SoporteTicketDetailScreen> createState() => _SoporteTicketDetailScreenState();
}

class _SoporteTicketDetailScreenState extends State<SoporteTicketDetailScreen> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    // Escuchamos los cambios en tiempo real del provider para reflejar las actualizaciones de estado instantáneamente
    final ticketProvider = Provider.of<TicketProvider>(context);
    
    // Buscamos la versión más actualizada de este ticket en la lista del provider
    final currentTicket = ticketProvider.tickets.firstWhere(
      (t) => t.id == widget.ticket.id, 
      orElse: () => widget.ticket,
    );

    final String statusFormatted = currentTicket.status.trim();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          "Folio #REQ-2026-${currentTicket.serialNumber.toString().padLeft(3, '0')}",
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- TARJETA PRINCIPAL DE DETALLES DEL REPORTE ---
                    Card(
                      color: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "INCIDENCIA DE USUARIO",
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8), letterSpacing: 0.5),
                                ),
                                _buildStatusBadge(statusFormatted),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "#REQ-2026-${currentTicket.serialNumber}",
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              "DETALLES DEL REPORTE",
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8), letterSpacing: 0.5),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFF1F5F9)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    currentTicket.title,
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF1E293B)),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    currentTicket.description,
                                    style: const TextStyle(color: Color(0xFF475569), fontSize: 13, height: 1.4),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text("CATEGORÍA", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8))),
                                      const SizedBox(height: 4),
                                      Text(
                                        _getCategoryName(currentTicket.categoryId, ticketProvider),
                                        style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1E293B), fontSize: 14),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text("PRIORIDAD ASIGNADA", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8))),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(Icons.warning_amber_rounded, size: 16, color: _getPriorityColor(currentTicket.priority)),
                                          const SizedBox(width: 4),
                                          Text(
                                            currentTicket.priority,
                                            style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1E293B), fontSize: 14),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (currentTicket.location != null && currentTicket.location!.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              const Text("UBICACIÓN INDICADA", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8))),
                              const SizedBox(height: 4),
                              Text(
                                currentTicket.location!,
                                style: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF334155), fontSize: 13),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // --- PANEL DE CONTROLES DEL TÉCNICO (DINÁMICO SEGÚN ESTADO) ---
                    _buildControlsPanel(currentTicket, ticketProvider),
                  ],
                ),
              ),
            ),

            // --- BOTÓN INFERIOR PERMANENTE: ABRIR CHAT ---
            if (statusFormatted != 'Cerrado')
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatRoomScreen(ticket: currentTicket),
                        ),
                      );
                    },
                    icon: const Icon(Icons.forum_rounded, color: Colors.white, size: 18),
                    label: const Text(
                      "Abrir Chat de Comunicación",
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A), // Slate Dark
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // --- RENDERS DE COMPONENTES AUXILIARES ---

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;

    switch (status.toLowerCase()) {
      case 'abierto':
        bgColor = const Color(0xFFFEF2F2);
        textColor = const Color(0xFFEF4444);
        break;
      case 'en proceso':
      case 'asignado':
        bgColor = const Color(0xFFFFF7ED);
        textColor = const Color(0xFFF97316);
        break;
      case 'resuelto':
        bgColor = const Color(0xFFF0FDF4);
        textColor = const Color(0xFF22C55E);
        break;
      default: // Cerrado
        bgColor = const Color(0xFFF1F5F9);
        textColor = const Color(0xFF64748B);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)),
      child: Text(
        status,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textColor),
      ),
    );
  }

  Widget _buildControlsPanel(Ticket ticket, TicketProvider provider) {
    final String currentStatus = ticket.status.trim().toLowerCase();

    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "CONTROLES DEL TÉCNICO",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8), letterSpacing: 0.5),
            ),
            const SizedBox(height: 16),
            if (_isProcessing)
              const Center(child: Padding(padding: EdgeInsets.all(10.0), child: CircularProgressIndicator(color: Color(0xFF0F172A))))
            else if (currentStatus == 'en proceso' || currentStatus == 'abierto' || currentStatus == 'asignado') ...[
              // --- VISTA 1: BOTÓN SOLUCIONADO ---
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => _manejarAccion(() => provider.resolverTicket(ticket.id)),
                  icon: const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
                  label: const Text("Solucionado (Marcar como Resuelto)", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981), // Verde Esmeralda
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                ),
              ),
            ] else if (currentStatus == 'resuelto') ...[
              // --- VISTA 2: CASO RESUELTO ESPERANDO DETERMINACIÓN ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB), // Fondo ámbar muy tenue
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: const Text(
                  "El caso está resuelto. Esperando aprobación final o cierre definitivo.",
                  style: TextStyle(color: Color(0xFFB45309), fontSize: 13, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: () => _manejarAccion(() => provider.cerrarTicketDefinitivamente(ticket.id)),
                  icon: const Icon(Icons.lock_outline, color: Colors.white, size: 18),
                  label: const Text("Cerrar Caso Definitivamente", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F172A), // Navy/Slate Oscuro
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: () => _manejarAccion(() => provider.reabrirTicket(ticket.id)),
                  icon: const Icon(Icons.refresh_rounded, color: Color(0xFFEF4444), size: 18),
                  label: const Text("Reabrir (Aún presenta fallas)", style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFFCA5A5)),
                    backgroundColor: const Color(0xFFFEF2F2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ] else ...[
              // --- VISTA 3: CASO CERRADO DEFINITIVAMENTE ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.archive_outlined, color: Color(0xFF64748B), size: 18),
                    SizedBox(width: 8),
                    Text(
                      "Este ticket ha sido archivado y cerrado.",
                      style: TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w500, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Future<void> _manejarAccion(Future<void> Function() accion) async {
    setState(() => _isProcessing = true);
    try {
      await accion();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Estado del ticket actualizado con éxito")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al procesar la solicitud: $e")),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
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

  String _getCategoryName(String categoryId, TicketProvider provider) {
    // Diccionario local para traducir el string identificador al nombre formal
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

    // Buscamos en el mapa usando minúsculas para evitar problemas de case-sensitivity
    final String key = categoryId.toLowerCase().trim();

    return categoriasMapeadas[key] ?? categoryId; 
    // Si no encuentra la clave en el mapa, muestra el valor original por seguridad
  }
}