import 'package:evos/screens/main_screen.dart';
import 'package:evos/services/progress_service.dart';
import 'package:evos/services/user_profile_service.dart';
import 'package:flutter/material.dart';
import 'package:evos/core/app_theme.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final UserProfileService _profileService = UserProfileService();
  final ProgressService _progressService = ProgressService();
  final PageController _pageController = PageController();

  int _currentStep = 0;

  double _age = 22;
  double _height = 175;
  double _weight = 75;

  bool _loading = false;

  double get _bmi {
    final heightInMeters = _height / 100;
    if (heightInMeters <= 0) return 0;
    return _weight / (heightInMeters * heightInMeters);
  }

  String get _bmiText {
    if (_bmi < 18.5) return 'Bajo peso';
    if (_bmi < 25) return 'Peso normal';
    if (_bmi < 30) return 'Sobrepeso';
    return 'Obesidad';
  }

  void _nextStep() {
    if (_currentStep < 3) {
      setState(() => _currentStep++);

      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      _save();
    }
  }

  void _previousStep() {
    if (_currentStep == 0) return;

    setState(() => _currentStep--);

    _pageController.animateToPage(
      _currentStep,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> _save() async {
    setState(() => _loading = true);

    try {
      await _profileService.saveInitialProfile(
        age: _age.round(),
        height: _height,
      );

      await _progressService.addBodyProgress(
        weight: _weight,
        photoUrl: null,
      );

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const MainScreen(),
        ),
        (_) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar perfil: $e')),
      );

      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String get _buttonText {
    if (_loading) return 'Guardando...';
    if (_currentStep == 3) return 'Empezar en EVOS';
    return 'Siguiente';
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_currentStep + 1) / 4;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/logo_text.png',
                    width: 180,
                  ),
                  const SizedBox(height: 24),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Paso ${_currentStep + 1} de 4',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _SliderStep(
                    icon: Icons.cake,
                    title: '¿Cuál es tu edad?',
                    subtitle:
                        'La edad ayuda a contextualizar tus datos físicos.',
                    valueText: '${_age.round()} años',
                    value: _age,
                    min: 12,
                    max: 90,
                    divisions: 78,
                    onChanged: (value) {
                      setState(() => _age = value);
                    },
                  ),
                  _SliderStep(
                    icon: Icons.height,
                    title: '¿Cuánto mides?',
                    subtitle:
                        'Usaremos tu altura para calcular métricas como el IMC.',
                    valueText: '${_height.round()} cm',
                    value: _height,
                    min: 120,
                    max: 220,
                    divisions: 100,
                    onChanged: (value) {
                      setState(() => _height = value);
                    },
                  ),
                  _SliderStep(
                    icon: Icons.monitor_weight,
                    title: 'Peso inicial',
                    subtitle:
                        'Este será tu primer registro en la evolución corporal.',
                    valueText: '${_weight.toStringAsFixed(1)} kg',
                    value: _weight,
                    min: 35,
                    max: 180,
                    divisions: 290,
                    onChanged: (value) {
                      setState(() => _weight = value);
                    },
                  ),
                  _SummaryStep(
                    age: _age.round(),
                    height: _height,
                    weight: _weight,
                    bmi: _bmi,
                    bmiText: _bmiText,
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _loading ? null : _previousStep,
                        child: const Text('Atrás'),
                      ),
                    ),
                  if (_currentStep > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _nextStep,
                      child: _loading
                          ? const CircularProgressIndicator()
                          : Text(_buttonText),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderStep extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  const _SliderStep({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 24),
        CircleAvatar(
          radius: 42,
          backgroundColor: AppTheme.primaryBlue,
          child: Icon(
            icon,
            size: 42,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 32),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 36),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Text(
                  valueText,
                  style: const TextStyle(
                    color: AppTheme.primaryBlue,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                Slider(
                  value: value,
                  min: min,
                  max: max,
                  divisions: divisions,
                  label: valueText,
                  onChanged: onChanged,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryStep extends StatelessWidget {
  final int age;
  final double height;
  final double weight;
  final double bmi;
  final String bmiText;

  const _SummaryStep({
    required this.age,
    required this.height,
    required this.weight,
    required this.bmi,
    required this.bmiText,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 24),
        const CircleAvatar(
          radius: 42,
          backgroundColor: AppTheme.primaryBlue,
          child: Icon(
            Icons.check,
            size: 42,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          'Resumen inicial',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Revisa tus datos antes de empezar.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 28),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.cake),
                title: const Text('Edad'),
                trailing: Text('$age años'),
              ),
              ListTile(
                leading: const Icon(Icons.height),
                title: const Text('Altura'),
                trailing: Text('${height.round()} cm'),
              ),
              ListTile(
                leading: const Icon(Icons.monitor_weight),
                title: const Text('Peso inicial'),
                trailing: Text('${weight.toStringAsFixed(1)} kg'),
              ),
              ListTile(
                leading: const Icon(Icons.calculate),
                title: const Text('IMC inicial'),
                subtitle: Text(bmiText),
                trailing: Text(bmi.toStringAsFixed(1)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}