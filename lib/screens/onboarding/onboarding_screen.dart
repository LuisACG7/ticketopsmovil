import 'package:flutter/material.dart';
import '../auth/login_screen.dart';
import '../../config/theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _onboardingData = [
    {
      "title": "Reporta Incidencias",
      "desc": "Levanta reportes de fallas de software o hardware en laboratorios del TecNM desde tu celular."
    },
    {
      "title": "Chat en Tiempo Real",
      "desc": "Mantente en comunicación directa con el equipo técnico asignado para resolver tu caso."
    },
    {
      "title": "Soluciones Inmediatas",
      "desc": "Consulta la base de conocimientos y evalúa la calidad del servicio técnico."
    }
  ];

  @override
  void dispose() {
    // Liberamos el controlador para evitar fugas de memoria
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (value) => setState(() => _currentPage = value),
                itemCount: _onboardingData.length,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.all(40.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.support_agent, size: 100, color: AppTheme.primaryBlue),
                      const SizedBox(height: 40),
                      Text(
                        _onboardingData[i]["title"]!,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _onboardingData[i]["desc"]!,
                        textAlign: TextAlign.center, // CORREGIDO: Sintaxis correcta de alineación
                        style: const TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_onboardingData.length, (index) => _buildDot(index)),
            ),
            Padding(
              padding: const EdgeInsets.all(40.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                onPressed: () {
                  if (_currentPage == _onboardingData.length - 1) {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                  } else {
                    _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
                  }
                },
                child: Text(_currentPage == _onboardingData.length - 1 ? "Comenzar" : "Siguiente"),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildDot(int index) {
    return Container(
      height: 10,
      width: _currentPage == index ? 25 : 10,
      margin: const EdgeInsets.only(right: 5),
      // CORREGIDO: El color ahora reside dentro de BoxDecoration junto con los bordes redondeados
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: _currentPage == index ? AppTheme.primaryBlue : Colors.grey,
      ),
    );
  }
}