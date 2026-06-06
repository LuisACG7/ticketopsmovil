import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../alumno/alumno_dashboard.dart';
import '../soporte/soporte_dashboard.dart';
import '../../../config/theme.dart';
import '../../../services/fcm_service.dart'; // IMPORTADO: Para activar el listener local

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  bool _isRegistering = false; // Alternar Login / Registro Manual
  String _selectedRole = 'Usuario'; // 'Usuario' o 'Soporte'
  String? _selectedCareer;
  String? _selectedDepartment;

  // Listas de datos para consistencia interna del TecNM Celaya
  final List<String> _carreras = [
    'Sistemas Computacionales',
    'Ingeniería Informática',
    'Industrial',
    'Mecatrónica',
    'Electrónica',
    'Gestión Empresarial'
  ];

  final List<String> _departamentos = [
    'Centro de Cómputo',
    'Sistemas y Computación',
    'Ciencias Básicas',
    'Ingeniería Industrial',
    'Servicios Escolares'
  ];

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _submitClassic() async {
    if (!_formKey.currentState!.validate()) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    try {
      if (_isRegistering) {
        bool success = await authProvider.signUpWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
          name: _nameController.text,
          role: _selectedRole,
          career: _selectedRole == 'Usuario' ? _selectedCareer : null,
          department: _selectedRole == 'Soporte' ? _selectedDepartment : null,
        );
        if (success && mounted) _navigateUser(authProvider);
      } else {
        bool success = await authProvider.signInWithEmail(
          _emailController.text,
          _passwordController.text,
        );
        if (success && mounted) _navigateUser(authProvider);
      }
    } catch (e) {
      String errorMessage = e.toString().replaceAll(RegExp(r'\[.*\]'), '').trim();
      if (errorMessage.contains('invalid-credential') || errorMessage.contains('wrong-password') || errorMessage.contains('user-not-found')) {
        _showSnackBar("Las credenciales ingresadas no coinciden o son incorrectas.");
      } else {
        _showSnackBar("Error: $errorMessage");
      }
    }
  }

  void _handleGoogleSignIn() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    String status = await authProvider.signInWithGoogle();

    if (status == "EXISTING_USER" && mounted) {
      _navigateUser(authProvider);
    } else if (status == "NEW_USER" && mounted) {
      _showGoogleProfileSetupModal(context, authProvider);
    } else if (status == "ERROR" && mounted) {
      _showSnackBar("Ocurrió un problema con la autenticación de Google.");
    }
  }

  // LÍNEA MODIFICADA: Aquí se activa la oreja de alertas con los datos reales del perfil obtenido
  void _navigateUser(AuthProvider authProvider) {
    final user = authProvider.currentUser;
    
    if (user != null) {
      // PUNTO CLAVE: Inicializa la escucha de Firestore filtrando por UID y Rol actuales
      FCMService().startListening(user.id, user.role);

      if (user.role == 'Soporte' || user.role == 'Admin') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SoporteDashboard()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AlumnoDashboard()));
      }
    }
  }

  void _showSnackBar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.primaryBlue,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_person, size: 75, color: AppTheme.accentGold),
                const SizedBox(height: 12),
                Text(
                  _isRegistering ? "Registro de Cuenta" : "Soporte Lince",
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const Text(
                  "Tecnológico Nacional de México en Celaya",
                  style: TextStyle(fontSize: 13, color: Colors.white70),
                ),
                const SizedBox(height: 28),

                if (_isRegistering) ...[
                  TextFormField(
                    controller: _nameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: _inputDecoration("Nombre Completo", Icons.person),
                    validator: (v) => v!.isEmpty ? 'Ingresa tu nombre' : null,
                  ),
                  const SizedBox(height: 16),
                  
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        "Registrarme como: ", 
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                      ),
                      ChoiceChip(
                        label: const Text("Alumno/Usuario"),
                        selected: _selectedRole == 'Usuario',
                        selectedColor: AppTheme.accentGold,
                        labelStyle: TextStyle(color: _selectedRole == 'Usuario' ? AppTheme.primaryBlue : Colors.black),
                        onSelected: (_) => setState(() => _selectedRole = 'Usuario'),
                      ),
                      ChoiceChip(
                        label: const Text("Técnico/Soporte"),
                        selected: _selectedRole == 'Soporte',
                        selectedColor: AppTheme.accentGold,
                        labelStyle: TextStyle(color: _selectedRole == 'Soporte' ? AppTheme.primaryBlue : Colors.black),
                        onSelected: (_) => setState(() => _selectedRole = 'Soporte'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (_selectedRole == 'Usuario')
                    DropdownButtonFormField<String>(
                      value: _selectedCareer,
                      decoration: _inputDecoration("Selecciona tu Carrera", Icons.school),
                      dropdownColor: AppTheme.primaryBlue,
                      style: const TextStyle(color: Colors.white),
                      items: _carreras.map((c) => DropdownMenuItem(
                        value: c, 
                        child: Text(c, style: const TextStyle(color: Colors.white))
                      )).toList(),
                      onChanged: (v) => setState(() => _selectedCareer = v),
                      validator: (v) => v == null ? 'Selecciona una carrera' : null,
                    )
                  else
                    DropdownButtonFormField<String>(
                      value: _selectedDepartment,
                      decoration: _inputDecoration("Selecciona tu Departamento", Icons.business),
                      dropdownColor: AppTheme.primaryBlue,
                      style: const TextStyle(color: Colors.white),
                      items: _departamentos.map((d) => DropdownMenuItem(
                        value: d, 
                        child: Text(d, style: const TextStyle(color: Colors.white))
                      )).toList(),
                      onChanged: (v) => setState(() => _selectedDepartment = v),
                      validator: (v) => v == null ? 'Selecciona un departamento' : null,
                    ),
                  const SizedBox(height: 12),
                ],

                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration("Correo Electrónico", Icons.email),
                  validator: (v) => v!.isEmpty ? 'Ingresa tu correo' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration("Contraseña", Icons.vpn_key),
                  validator: (v) => v!.length < 6 ? 'Mínimo 6 caracteres' : null,
                ),
                const SizedBox(height: 24),

                authProvider.isLoading
                    ? const CircularProgressIndicator(color: AppTheme.accentGold)
                    : Column(
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentGold,
                              foregroundColor: AppTheme.primaryBlue,
                              minimumSize: const Size.fromHeight(50),
                            ),
                            onPressed: _submitClassic,
                            child: Text(_isRegistering ? "Confirmar Registro" : "Iniciar Sesión"),
                          ),
                          TextButton(
                            onPressed: () => setState(() => _isRegistering = !_isRegistering),
                            child: Text(
                              _isRegistering ? "¿Ya tienes cuenta? Inicia sesión" : "¿No tienes cuenta institucional? Regístrate",
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ),
                          const Divider(color: Colors.white30, height: 24),
                          
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppTheme.primaryBlue,
                              minimumSize: const Size.fromHeight(50),
                            ),
                            icon: const Icon(Icons.g_mobiledata, size: 30, color: Colors.red),
                            label: const Text("Continuar con Google"),
                            onPressed: _handleGoogleSignIn,
                          ),
                        ],
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      prefixIcon: Icon(icon, color: AppTheme.accentGold),
      filled: true,
      fillColor: Colors.white.withOpacity(0.1),
      enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white30), borderRadius: BorderRadius.circular(8)),
      focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: AppTheme.accentGold), borderRadius: BorderRadius.circular(8)),
      errorBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.red), borderRadius: BorderRadius.circular(8)),
      focusedErrorBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.red), borderRadius: BorderRadius.circular(8)),
    );
  }

  void _showGoogleProfileSetupModal(BuildContext ctx, AuthProvider provider) {
    String modalRole = 'Usuario';
    String? modalCareer;
    String? modalDept;

    showModalBottomSheet(
      context: ctx,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 24, left: 24, right: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Completa tu Perfil Lince", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                  const SizedBox(height: 6),
                  const Text("Detectamos que es tu primer ingreso con Google. Por favor selecciona tu rol y datos institucionales:", style: TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ChoiceChip(
                        label: const Text("Alumno"),
                        selected: modalRole == 'Usuario',
                        onSelected: (_) => setModalState(() => modalRole = 'Usuario'),
                      ),
                      const SizedBox(width: 12),
                      ChoiceChip(
                        label: const Text("Soporte Técnico"),
                        selected: modalRole == 'Soporte',
                        onSelected: (_) => setModalState(() => modalRole = 'Soporte'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (modalRole == 'Usuario')
                    DropdownButtonFormField<String>(
                      hint: const Text("Selecciona tu Carrera"),
                      items: _carreras.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) => setModalState(() => modalCareer = v),
                    )
                  else
                    DropdownButtonFormField<String>(
                      hint: const Text("Selecciona tu Departamento"),
                      items: _departamentos.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                      onChanged: (v) => setModalState(() => modalDept = v),
                    ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue, minimumSize: const Size.fromHeight(50)),
                    onPressed: () async {
                      if (modalRole == 'Usuario' && modalCareer == null) return;
                      if (modalRole == 'Soporte' && modalDept == null) return;

                      Navigator.pop(context);
                      bool saved = await provider.completeGoogleRegistration(
                        role: modalRole,
                        career: modalRole == 'Usuario' ? modalCareer : null,
                        department: modalRole == 'Soporte' ? modalDept : null,
                      );
                      if (saved) {
                        _navigateUser(provider);
                      }
                    },
                    child: const Text("Finalizar e Ingresar", style: TextStyle(color: Colors.white)),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }
}