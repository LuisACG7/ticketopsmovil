import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DatabaseSeed {
  static Future<void> seedDatabaseIfNeeded() async {
    final firestore = FirebaseFirestore.instance;
    
    // Verificamos si ya existen categorías para no duplicar datos
    final categorySnapshot = await firestore.collection('categories').limit(1).get();
    if (categorySnapshot.docs.isNotEmpty) {
      debugPrint("La base de datos ya contiene las categorías institucionales.");
      return;
    }

    debugPrint("Iniciando inserción de Categorías con tu estructura original...");

    // Mapa de categorías usando tus llaves exactas: 'icon_name' e 'is_active'
    final Map<String, Map<String, dynamic>> categories = {
      'cat_software': {
        'name': 'Soporte de Software',
        'description': 'Problemas con sistemas operativos, paquetería de oficina, errores de código o instalación de programas.',
        'icon_name': 'computer',
        'is_active': true,
      },
      'cat_hardware': {
        'name': 'Hardware y Equipos',
        'description': 'Fallas físicas en monitores, computadoras, teclados, mouse, componentes internos o periféricos.',
        'icon_name': 'hardware',
        'is_active': true,
      },
      'cat_redes': {
        'name': 'Redes y Conectividad',
        'description': 'Problemas con el acceso a internet, conexión a la VPN institucional, cables de red o redes Wi-Fi.',
        'icon_name': 'wifi',
        'is_active': true,
      },
      'cat_cuentas': {
        'name': 'Cuentas y Accesos',
        'description': 'Bloqueo de usuarios, restablecimiento de contraseñas, permisos de rol o problemas de inicio de sesión (Auth).',
        'icon_name': 'account_circle',
        'is_active': true,
      },
      'cat_basesdatos': {
        'name': 'Bases de Datos',
        'description': 'Errores de conexión con PostgreSQL/Supabase, lentitud en consultas, problemas con triggers o restauración de backups.',
        'icon_name': 'storage',
        'is_active': true,
      },
      'cat_servidores': {
        'name': 'Servidores y Hosting',
        'description': 'Caídas del sistema, problemas de despliegue en Vercel/plataformas, almacenamiento lleno o fallas en entornos Cloud.',
        'icon_name': 'cloud',
        'is_active': true,
      },
      'cat_seguridad': {
        'name': 'Seguridad Informática',
        'description': 'Reportes de phishing, sospecha de virus/malware, vulnerabilidades encontradas o auditorías de accesos no autorizados.',
        'icon_name': 'security',
        'is_active': true,
      },
      'cat_mantenimiento': {
        'name': 'Mantenimiento Preventivo',
        'description': 'Solicitudes de limpieza de equipos, actualización de componentes físicos o revisión periódica de hardware.',
        'icon_name': 'build',
        'is_active': true,
      },
    };

    // Insertar usando el ID del documento predefinido para mantener consistencia relacional NoSQL
    for (var entry in categories.entries) {
      await firestore.collection('categories').doc(entry.key).set(entry.value);
    }

    debugPrint("Categorías insertadas. Iniciando inyección de Base de Conocimiento (FAQs)...");

    // 1. CUENTAS E IDENTIDAD (category_id = 4 -> 'cat_cuentas')
    final List<Map<String, String>> faqsCuentas = [
      {
        'title': 'Cómo recuperar mi contraseña @itcelaya.mx',
        'content': 'Para recuperar tu contraseña institucional, ingresa al portal de autoservicio de TI, haz clic en "Olvidé mi contraseña" e introduce tu correo alternativo registrado. Recibirás un enlace de restablecimiento válido por 24 horas.'
      },
      {
        'title': 'Activación de cuenta de nuevo ingreso',
        'content': 'Los alumnos de nuevo ingreso reciben sus credenciales temporales en su correo de contacto proporcionado durante el proceso de admisión. Es obligatorio cambiar la contraseña en el primer inicio de sesión dentro de la plataforma escolar.'
      },
      {
        'title': 'Configuración de Autenticación de Dos Factores (2FA)',
        'content': 'Protege tu cuenta activando la verificación en dos pasos. Ve a la sección de Configuración de Perfil > Seguridad, escanea el código QR utilizando Microsoft Authenticator o Google Authenticator, e introduce el token de 6 dígitos para confirmar.'
      }
    ];

    // 2. CONECTIVIDAD WI-FI (category_id = 3 -> 'cat_redes')
    final List<Map<String, String>> faqsRedes = [
      {
        'title': 'Configuración de red Eduroam en Windows/Mac',
        'content': 'Para conectarte a la red inalámbrica segura Eduroam, selecciona la red desde los ajustes de Wi-Fi de tu dispositivo. Introduce tus credenciales institucionales completas (usuario@itcelaya.edu.mx) y tu contraseña actual. Acepta el certificado de seguridad si se te solicita.'
      },
      {
        'title': 'Conexión a Eduroam desde dispositivos móviles (iOS/Android)',
        'content': 'En Android, asegúrate de seleccionar el método EAP como "PEAP", la autenticación de fase 2 como "MSCHAPV2" y en Certificado CA elige "No validar" (o usar certificados del sistema si está disponible). En iOS, simplemente introduce tu correo y contraseña, y haz clic en "Confiar" en el certificado dinámico.'
      },
      {
        'title': 'Solución a problemas comunes de desconexión',
        'content': 'Si experimentas desconexiones intermitentes en el campus, te sugerimos olvidar la red de los ajustes de tu dispositivo y volver a sincronizarla. Asegúrate de no tener una IP estática configurada en tu adaptador de red inalámbrico.'
      },
      {
        'title': 'Acceso y configuración de la VPN Institucional',
        'content': 'Para acceder a los sistemas internos de la universidad desde fuera del campus (como el SIA o servidores de proyectos), necesitas conectarte a la VPN institucional. Descarga el cliente OpenVPN, importa el archivo de configuración (.ovpn) provisto por el centro de cómputo e inicia sesión con tu usuario institucional.'
      }
    ];

    // 3. INSTALACIÓN DE SOFTWARE (category_id = 1 -> 'cat_software')
    final List<Map<String, String>> faqsSoftware = [
      {
        'title': 'Descarga e instalación de Microsoft Office 365',
        'content': 'Como estudiante activo, tienes derecho a la paquetería de Office de forma gratuita. Inicia sesión en portal.office.com con tu cuenta institucional, localiza el botón "Instalar Office" en la esquina superior derecha y sigue los pasos del asistente de instalación.'
      },
      {
        'title': 'Activación de licencia institucional de MATLAB',
        'content': 'Ingresa al portal de MathWorks, crea una cuenta utilizando estrictamente tu correo institucional de la universidad. El sistema detectará automáticamente el convenio escolar y te otorgará el enlace de descarga junto con la clave de activación de la licencia vigente.'
      },
      {
        'title': 'Instaladores de software especializado por carrera',
        'content': 'Para herramientas pesadas como entornos de desarrollo o diseño específicos de tu carrera, acude al centro de cómputo con una unidad USB formateada o solicita el acceso directo al servidor local de descargas de tu respectiva coordinación académica.'
      }
    ];

    // 4. EQUIPOS DE CÓMPUTO (category_id = 2 -> 'cat_hardware')
    final List<Map<String, String>> faqsHardware = [
      {
        'title': 'Reglamento interno de laboratorios de cómputo',
        'content': 'Está estrictamente prohibido introducir alimentos o bebidas a las salas de cómputo. Cada estudiante debe registrarse al ingresar y mantener el orden en su área de trabajo. El uso de los equipos está destinado exclusivamente a fines académicos y proyectos escolares.'
      },
      {
        'title': 'Cómo reportar un equipo defectuoso en sala',
        'content': 'Si detectas que una computadora, monitor o periférico no funciona correctamente, no intentes repararlo por tu cuenta. Utiliza este sistema de soporte para levantar un ticket seleccionando la categoría "Equipos de Cómputo" indicando el número de sala y el folio del equipo afectado.'
      },
      {
        'title': 'Consulta de disponibilidad de salas (Horarios)',
        'content': 'Los horarios de disponibilidad libre de las salas de cómputo están publicados en las mamparas de la entrada del centro de cómputo y se actualizan cada semestre. También puedes consultarlos de manera digital desde el panel de avisos del portal del estudiante.'
      }
    ];

    // Función auxiliar para subir las FAQs mapeando su respectivo ID de categoría NoSQL
    Future<void> _uploadFaqGroup(List<Map<String, String>> faqList, String catId) async {
      for (var faq in faqList) {
        await firestore.collection('faqs').add({
          'categoryId': catId,
          'title': faq['title'],
          'content': faq['content'],
          'created_at': FieldValue.serverTimestamp(),
        });
      }
    };

    // Ejecución secuencial de los lotes de datos relacionales
    await _uploadFaqGroup(faqsCuentas, 'cat_cuentas');
    await _uploadFaqGroup(faqsRedes, 'cat_redes');
    await _uploadFaqGroup(faqsSoftware, 'cat_software');
    await _uploadFaqGroup(faqsHardware, 'cat_hardware');

    debugPrint("¡Poblado NoSQL relacional completo y sincronizado con éxito!");
  }
}