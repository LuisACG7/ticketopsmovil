import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/ticket_provider.dart';
import '../../models/ticket.dart'; 
import 'menu_lateral.dart';

class TicketsAsignadosScreen extends StatefulWidget {
  const TicketsAsignadosScreen({super.key});

  @override
  State<TicketsAsignadosScreen> createState() => _TicketsAsignadosScreenState();
}

class _TicketsAsignadosScreenState extends State<TicketsAsignadosScreen> {

  @override
  void initState() {
    super.initState();
    // Disparar las escuchas en tiempo real al inicializar la vista
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<TicketProvider>(context, listen: false);
      provider.listenAllTickets();        // Sincroniza todos los tickets de la BD
      provider.listenTecnicosSoporte();   // Sincroniza los usuarios con rol 'Soporte'
    });
  }

  @override
  Widget build(BuildContext context) {
    final ticketProvider = Provider.of<TicketProvider>(context);
    
    // Filtra todos los estados válidos para el área de soporte
    final ticketsAsignados = ticketProvider.tickets.where((t) {
      final estado = (t.status ?? '').toLowerCase().trim();
      return estado == 'abierto' || 
             estado == 'en proceso' || 
             estado == 'resuelto' ||
             estado == 'cerrado';
    }).toList();

    // Jalar los técnicos reales mapeados directamente desde tu Firestore
    final listaTecnicosSoporte = ticketProvider.tecnicosSoporte;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Panel Operacional de Tickets", 
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0F172A), 
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: const MenuLateral(rutaActual: '/tickets-asignados'),
      backgroundColor: const Color(0xFFF8FAFC), 
      // Cambiamos el scroll general por un layout limpio para evitar colisión de gestos con el Dropdown
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Asignación directa de técnicos y control de estados de reparación.",
                style: TextStyle(color: Color(0xFF64748B), fontSize: 14, fontWeight: FontWeight.w400),
              ),
              const SizedBox(height: 24),

              // --- CONTENEDOR PRINCIPAL ---
              Expanded(
                child: Card(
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
                        const Text(
                          "SEGUIMIENTO DE INCIDENCIAS VIGENTES",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E293B), letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 16),
                        const Divider(color: Color(0xFFE2E8F0), height: 1),
                        const SizedBox(height: 12),

                        Expanded(
                          child: ticketsAsignados.isEmpty
                              ? const Center(
                                  child: Text(
                                    "No se encontraron tickets en la base de datos.",
                                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14, fontWeight: FontWeight.w500),
                                  ),
                                )
                              : LayoutBuilder(
                                  builder: (context, box) {
                                    final esPantallaAncha = box.maxWidth > 800;

                                    if (esPantallaAncha) {
                                      // --- MODO WEB / DESKTOP ---
                                      return Column(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(vertical: 10.0),
                                            color: const Color(0xFFF8FAFC),
                                            child: Row(
                                              children: const [
                                                SizedBox(width: 80, child: Text("FOLIO", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF64748B)))),
                                                Expanded(flex: 3, child: Text("TÍTULO DE INCIDENCIA", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF64748B)))),
                                                Expanded(flex: 2, child: Text("USUARIO REPORTA", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF64748B)))),
                                                Expanded(flex: 2, child: Text("ASIGNAR TÉCNICO", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF64748B)))),
                                                SizedBox(width: 100, child: Center(child: Text("PRIORIDAD", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF64748B))))),
                                                SizedBox(width: 80, child: Center(child: Text("ESTADO", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF64748B))))),
                                              ],
                                            ),
                                          ),
                                          const Divider(color: Color(0xFFE2E8F0), height: 1),
                                          
                                          Expanded(
                                            child: ListView.separated(
                                              itemCount: ticketsAsignados.length,
                                              separatorBuilder: (_, __) => const Divider(color: Color(0xFFF1F5F9), height: 1),
                                              itemBuilder: (context, i) {
                                                final ticket = ticketsAsignados[i];
                                                return Padding(
                                                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                                                  child: Row(
                                                    children: [
                                                      SizedBox(
                                                        width: 80,
                                                        child: Text("#${ticket.serialNumber}", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569), fontSize: 13)),
                                                      ),
                                                      Expanded(
                                                        flex: 3,
                                                        child: Text(
                                                          ticket.title,
                                                          maxLines: 1,
                                                          overflow: TextOverflow.ellipsis,
                                                          style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1E293B), fontSize: 14),
                                                        ),
                                                      ),
                                                      Expanded(
                                                        flex: 2,
                                                        child: Text(ticket.userId, style: const TextStyle(color: Color(0xFF334155), fontSize: 13)),
                                                      ),
                                                      Expanded(
                                                        flex: 2,
                                                        // Envoltura con Material para asegurar que responda al Touch en entornos Web/Desktop
                                                        child: Material(
                                                          color: Colors.transparent,
                                                          child: _buildDropdownTecnicos(context, ticket, listaTecnicosSoporte, ticketProvider),
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: 100,
                                                        child: Center(child: _buildBadge(ticket.priority, _getPriorityColor(ticket.priority))),
                                                      ),
                                                      SizedBox(
                                                        width: 80,
                                                        child: Center(child: _buildBadge(ticket.status, _getStatusColor(ticket.status))),
                                                      )
                                                    ],
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      );
                                    } else {
                                      // --- MODO DISPOSITIVOS MÓVILES ---
                                      return ListView.separated(
                                        itemCount: ticketsAsignados.length,
                                        separatorBuilder: (_, __) => const Divider(color: Color(0xFFE2E8F0), height: 1),
                                        itemBuilder: (context, i) {
                                          final ticket = ticketsAsignados[i];
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                                            child: ListTile(
                                              contentPadding: EdgeInsets.zero,
                                              title: Text(
                                                "#${ticket.serialNumber} - ${ticket.title}",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF1E293B)),
                                              ),
                                              subtitle: Padding(
                                                padding: const EdgeInsets.only(top: 6.0),
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text("ID Solicitante: ${ticket.userId}", style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                                    const SizedBox(height: 6),
                                                    const Text("Asignar Técnico de Soporte:", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF475569))),
                                                    const SizedBox(height: 4),
                                                    
                                                    Material(
                                                      color: Colors.transparent,
                                                      child: _buildDropdownTecnicos(context, ticket, listaTecnicosSoporte, ticketProvider),
                                                    ),
                                                    
                                                    const SizedBox(height: 10),
                                                    Row(
                                                      children: [
                                                        _buildBadge(ticket.priority, _getPriorityColor(ticket.priority)),
                                                        const SizedBox(width: 8),
                                                        _buildBadge(ticket.status, _getStatusColor(ticket.status)),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    }
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- COMPONENTE DROPDOWN CORREGIDO ---
  Widget _buildDropdownTecnicos(BuildContext context, Ticket ticket, List<Map<String, String>> tecnicos, TicketProvider provider) {
    String? idDelTecnico = ticket.technicianId;

    // Verificar si el ID existe en el listado real de soporte descargado de Firebase
    String? valorActual = tecnicos.any((element) => element['id'] == idDelTecnico) 
        ? idDelTecnico 
        : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      height: 38,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1)
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: valorActual,
          hint: const Text("Sin Asignar", style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF475569)),
          style: const TextStyle(color: Color(0xFF1E293B), fontSize: 13, fontWeight: FontWeight.w500),
          // Se añade propiedad para asegurar que el dropdown no se dibuje detrás de otros elementos
          dropdownColor: Colors.white,
          items: tecnicos.map((Map<String, String> tecnico) {
            return DropdownMenuItem<String>(
              value: tecnico['id'], 
              child: Text(tecnico['nombre']!, style: const TextStyle(fontSize: 12, color: Color(0xFF1E293B))),
            );
          }).toList(),
          onChanged: (String? nuevoTecnicoId) async {
            if (nuevoTecnicoId != null && nuevoTecnicoId != valorActual) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Actualizando técnico en Firestore...'), duration: Duration(milliseconds: 500)),
              );
              
              try {
                await provider.assignTechnician(ticket.id, nuevoTecnicoId);
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Operación exitosa. Técnico asignado.'), backgroundColor: Colors.green),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error de sincronización: $e'), backgroundColor: Colors.red),
                );
              }
            }
          },
        ),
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
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.3),
      ),
    );
  }

  Color _getPriorityColor(String p) {
    switch (p.toLowerCase().trim()) {
      case 'alta': 
        return Colors.red.shade600;
      case 'baja': 
        return Colors.blueGrey.shade600;
      default: 
        return Colors.orange.shade600;
    }
  }

  Color _getStatusColor(String? s) {
    if (s == null) return Colors.blue.shade600;
    switch (s.toLowerCase().trim()) {
      case 'resuelto': 
        return Colors.green.shade600;
      case 'cerrado': 
        return Colors.grey.shade600;
      case 'en proceso': 
        return Colors.indigo.shade600;
      case 'abierto':
      default: 
        return Colors.blue.shade600;
    } 
  }
}