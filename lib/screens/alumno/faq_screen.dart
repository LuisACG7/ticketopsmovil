import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/faq.dart';
import 'alumno_drawer.dart';
import '../../../config/theme.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Estructura master local para renderizar nombres legibles de tus categorías NoSQL
  final Map<String, String> _categoryNames = {
    'cat_cuentas': 'Cuentas y Accesos',
    'cat_redes': 'Redes y Conectividad',
    'cat_software': 'Soporte de Software',
    'cat_hardware': 'Hardware y Equipos',
    'cat_basesdatos': 'Bases de Datos',
    'cat_servidores': 'Servidores y Hosting',
    'cat_seguridad': 'Seguridad Informática',
    'cat_mantenimiento': 'Mantenimiento Preventivo',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Base de Conocimientos"),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
      ),
      drawer: const AlumnoDrawer(currentRoute: 'faq'),
      body: FutureBuilder<QuerySnapshot>(
        future: _firestore.collection('faqs').get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primaryBlue));
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error al cargar la información: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No hay respuestas registradas en este momento."));
          }

          // Parseamos la lista plana de Firestore a objetos FaqItem
          List<FaqItem> allFaqs = snapshot.data!.docs.map((doc) {
            return FaqItem.fromMap(doc.data() as Map<String, dynamic>, doc.id);
          }).toList();

          // Agrupamos dinámicamente en memoria las FAQs por su llave categórica NoSQL
          Map<String, List<FaqItem>> groupedFaqs = {};
          for (var faq in allFaqs) {
            groupedFaqs.putIfAbsent(faq.categoryId, () => []).add(faq);
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            itemCount: groupedFaqs.keys.length,
            itemBuilder: (context, index) {
              String catId = groupedFaqs.keys.elementAt(index);
              List<FaqItem> categoryFaqs = groupedFaqs[catId]!;
              String categoryTitle = _categoryNames[catId] ?? 'Soporte General';

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: ExpansionTile(
                  leading: Icon(_getCategoryIcon(catId), color: AppTheme.primaryBlue),
                  title: Text(
                    categoryTitle,
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue),
                  ),
                  childrenPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  iconColor: AppTheme.accentGold,
                  collapsedIconColor: AppTheme.primaryBlue,
                  children: categoryFaqs.map((faq) {
                    return Card(
                      color: Colors.grey.shade50,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: ExpansionTile(
                        title: Text(
                          faq.title,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 14, top: 4),
                            child: Text(
                              faq.content,
                              textAlign: TextAlign.justify,
                              style: const TextStyle(fontSize: 13, height: 1.4, color: Colors.black54),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }

  IconData _getCategoryIcon(String catId) {
    switch (catId) {
      case 'cat_software': return Icons.computer;
      case 'cat_hardware': return Icons.build;
      case 'cat_redes': return Icons.wifi;
      case 'cat_cuentas': return Icons.account_circle;
      case 'cat_basesdatos': return Icons.storage;
      case 'cat_servidores': return Icons.cloud;
      case 'cat_seguridad': return Icons.security;
      default: return Icons.help;
    }
  }
}