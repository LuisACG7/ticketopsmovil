import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import 'create_ticket_screen.dart';
import 'ticket_detail_screen.dart';
import '../shared/profile_screen.dart';
import 'alumno_drawer.dart';
import '../../../config/theme.dart';

class AlumnoDashboard extends StatefulWidget {
  const AlumnoDashboard({super.key});

  @override
  State<AlumnoDashboard> createState() => _AlumnoDashboardState();
}

class _AlumnoDashboardState extends State<AlumnoDashboard> {
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      Provider.of<TicketProvider>(context, listen: false).listenUserTickets(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final ticketProvider = Provider.of<TicketProvider>(context);
    final user = authProvider.currentUser;

    // Filtrado local reactivo por texto o número de ticket
    final filteredTickets = ticketProvider.tickets.where((ticket) {
      final titleLower = ticket.title.toLowerCase();
      final serialLower = ticket.serialNumber.toString().toLowerCase();
      final queryLower = _searchQuery.toLowerCase();
      return titleLower.contains(queryLower) || serialLower.contains(queryLower);
    }).toList();

    // CORRECCIÓN DE CONTEO: Uso de .toLowerCase() para evitar fallos por mayúsculas/minúsculas
    int abiertos = ticketProvider.tickets.where((t) {
      final s = t.status.toLowerCase();
      return s == 'abierto' || s == 'abiertos';
    }).length;

    int enProceso = ticketProvider.tickets.where((t) {
      return t.status.toLowerCase() == 'en proceso';
    }).length;

    int resueltos = ticketProvider.tickets.where((t) {
      final s = t.status.toLowerCase();
      return s == 'resuelto' || s == 'finalizado' || s == 'cerrado';
    }).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mis Reportes"),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        actions: [
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                radius: 18,
                child: ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: user?.avatarUrl ?? '',
                    placeholder: (context, url) => const Icon(Icons.person, color: Colors.grey),
                    errorWidget: (context, url, error) => const Icon(Icons.person, color: Colors.grey),
                    fit: BoxFit.cover,
                    width: 36,
                    height: 36,
                  ),
                ),
              ),
            ),
          )
        ],
      ),
      drawer: const AlumnoDrawer(currentRoute: 'dashboard'),
      body: Column(
        children: [
          // 1. Panel de Métricas Cuantitativas Ajustado
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: _buildMetricCard("Abiertos", abiertos.toString(), Colors.orange),
                ),
                const SizedBox(width: 8), 
                Expanded(
                  child: _buildMetricCard("En Proceso", enProceso.toString(), Colors.blue),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard("Resueltos", resueltos.toString(), Colors.green),
                ),
              ],
            ),
          ),

          // 2. Barra de Búsqueda Dinámica
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: "Buscar por título o # folio...",
                prefixIcon: const Icon(Icons.search, color: AppTheme.primaryBlue),
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: AppTheme.primaryBlue),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // 3. Listado de Tickets Adaptable
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (filteredTickets.isEmpty) {
                  return const Center(child: Text("No se encontraron reportes asignados.", style: TextStyle(color: Colors.grey)));
                }
                if (constraints.maxWidth > 600) {
                  return _buildGridTickets(filteredTickets);
                }
                return _buildListTickets(filteredTickets);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.accentGold,
        foregroundColor: AppTheme.primaryBlue,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateTicketScreen())),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  // CORRECCIÓN: Se removió el Expanded interno redundante para evitar desbordamientos visuales
  Widget _buildMetricCard(String title, String count, Color indicatorColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.15), blurRadius: 6, offset: const Offset(0, 3))],
        border: Border(left: BorderSide(color: indicatorColor, width: 5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title, 
            style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            count, 
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)
          ),
        ],
      ),
    );
  }

  Widget _buildListTickets(List filteredList) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: filteredList.length,
      itemBuilder: (context, i) {
        final ticket = filteredList[i];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            title: Text(
              "#${ticket.serialNumber} - ${ticket.title}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(ticket.description, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: Chip(
              label: Text(ticket.status, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              backgroundColor: _getStatusColor(ticket.status).withOpacity(0.15),
              side: BorderSide(color: _getStatusColor(ticket.status)),
            ),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TicketDetailScreen(ticket: ticket))),
          ),
        );
      },
    );
  }

  Widget _buildGridTickets(List filteredList) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 3.5, crossAxisSpacing: 12, mainAxisSpacing: 12),
      itemCount: filteredList.length,
      itemBuilder: (context, i) {
        final ticket = filteredList[i];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: ListTile(
            title: Text("#${ticket.serialNumber} - ${ticket.title}", style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(ticket.status, style: TextStyle(color: _getStatusColor(ticket.status), fontWeight: FontWeight.w600)),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TicketDetailScreen(ticket: ticket))),
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'abierto': return Colors.orange;
      case 'en proceso': return Colors.blue;
      case 'resuelto': 
      case 'cerrado': return Colors.green;
      default: return Colors.grey;
    }
  }
}