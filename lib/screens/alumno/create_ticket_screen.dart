import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../models/category.dart'; // Importación obligatoria del modelo

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  File? _selectedFile;

  String? _selectedCategoryId;
  String _selectedPriority = 'Media'; 

  @override
  void initState() {
    super.initState();
    // Llamada segura tras el renderizado para empezar a escuchar las categorías de Firebase
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TicketProvider>(context, listen: false).listenCategories();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ticketProvider = Provider.of<TicketProvider>(context);
    final user = Provider.of<AuthProvider>(context).currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Nuevo Reporte")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Título de la Incidencia'),
                validator: (v) => v!.isEmpty ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Descripción detallada'),
                validator: (v) => v!.isEmpty ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'Ubicación (Aula/Laboratorio)'),
              ),
              const SizedBox(height: 20),

              // LISTA DESPLEGABLE CONECTADA A TU MODELO CATEGORY
              const Text("CATEGORÍA *", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blueGrey)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCategoryId,
                hint: const Text("Selecciona una categoría"),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                // Aquí usamos dinámicamente la lista de categorías del proveedor
                items: ticketProvider.categories.map((Category cat) {
                  return DropdownMenuItem<String>(
                    value: cat.id, // Guardamos el ID de Firestore
                    child: Text(cat.name), // Mostramos el Nombre legible
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategoryId = value;
                  });
                },
                validator: (v) => v == null ? 'Por favor selecciona una categoría' : null,
              ),
              const SizedBox(height: 20),

              // SELECCIÓN DE PRIORIDAD ADAPTADA SIN DESBORDAMIENTO
              const Text("NIVEL DE PRIORIDAD *", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blueGrey)),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildPriorityButton(label: "Baja", color: Colors.green),
                  const SizedBox(width: 8),
                  _buildPriorityButton(label: "Media", color: Colors.orange),
                  const SizedBox(width: 8),
                  _buildPriorityButton(label: "Alta", color: Colors.red),
                ],
              ),
              const SizedBox(height: 24),

              // ADJUNTAR ARCHIVOS
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () async {
                      FilePickerResult? res = await FilePicker.platform.pickFiles(
                        type: FileType.image,
                      );
                      
                      if (res != null && res.files.single.path != null) {
                        setState(() {
                          _selectedFile = File(res.files.single.path!);
                        });
                      }
                    },
                    icon: const Icon(Icons.image),
                    label: const Text("Adjuntar Evidencia"),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      _selectedFile != null ? "Evidencia Cargada" : "Sin archivo",
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // PROCESO DE ENVÍO
              ticketProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () async {
                        if (_formKey.currentState!.validate() && user != null) {
                          await ticketProvider.createTicket(
                            title: _titleController.text,
                            description: _descController.text,
                            categoryId: _selectedCategoryId!, // Se envía el ID seleccionado
                            priority: _selectedPriority,
                            userId: user.id,
                            location: _locationController.text,
                            evidenceFile: _selectedFile,
                          );
                          if (context.mounted) Navigator.pop(context);
                        }
                      },
                      child: const Text("Enviar Ticket"),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityButton({required String label, required Color color}) {
    bool isSelected = _selectedPriority == label;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedPriority = label;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.15) : Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? color : Colors.grey[700],
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}