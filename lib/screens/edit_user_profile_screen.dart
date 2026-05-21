import 'package:evos/models/body_progress.dart';
import 'package:evos/models/user_profile.dart';
import 'package:evos/services/progress_service.dart';
import 'package:evos/services/user_profile_service.dart';
import 'package:flutter/material.dart';
import 'package:evos/core/app_theme.dart';

class EditUserProfileScreen extends StatefulWidget {
  final UserProfile profile;

  const EditUserProfileScreen({
    super.key,
    required this.profile,
  });

  @override
  State<EditUserProfileScreen> createState() => _EditUserProfileScreenState();
}

class _EditUserProfileScreenState extends State<EditUserProfileScreen> {
  final UserProfileService _profileService = UserProfileService();
  final ProgressService _progressService = ProgressService();

  late double _age;
  late double _height;

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _age = widget.profile.age.toDouble();
    _height = widget.profile.height;
  }

  Future<void> _save() async {
    setState(() => _loading = true);

    await _profileService.updateProfile(
      age: _age.round(),
      height: _height,
    );

    if (!mounted) return;

    setState(() => _loading = false);
    Navigator.pop(context);
  }

  double _bmi(double weight) {
    final heightInMeters = _height / 100;
    if (heightInMeters <= 0) return 0;
    return weight / (heightInMeters * heightInMeters);
  }

  String _bmiText(double bmi) {
    if (bmi < 18.5) return 'Bajo peso';
    if (bmi < 25) return 'Peso normal';
    if (bmi < 30) return 'Sobrepeso';
    return 'Obesidad';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar datos personales'),
      ),
      body: StreamBuilder<List<BodyProgress>>(
        stream: _progressService.getBodyProgress(),
        builder: (context, snapshot) {
          final progress = snapshot.data ?? [];
          final double currentWeight =
              progress.isNotEmpty ? progress.last.weight.toDouble() : 0.0;

          final double bmi = currentWeight > 0 ? _bmi(currentWeight) : 0.0;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SliderCard(
                title: 'Edad',
                valueText: '${_age.round()} años',
                value: _age,
                min: 12,
                max: 90,
                divisions: 78,
                onChanged: (value) {
                  setState(() => _age = value);
                },
              ),
              _SliderCard(
                title: 'Altura',
                valueText: '${_height.round()} cm',
                value: _height,
                min: 120,
                max: 220,
                divisions: 100,
                onChanged: (value) {
                  setState(() => _height = value);
                },
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.monitor_weight),
                  title: const Text('Peso actual'),
                  subtitle: currentWeight > 0
                      ? Text(
                          '${currentWeight.toStringAsFixed(1)} kg\nSe actualiza desde evolución corporal.',
                        )
                      : const Text(
                          'Todavía no hay peso registrado.',
                        ),
                ),
              ),
              if (currentWeight > 0)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.calculate),
                    title: Text('IMC actual: ${bmi.toStringAsFixed(1)}'),
                    subtitle: Text(_bmiText(bmi)),
                  ),
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loading ? null : _save,
                child: _loading
                    ? const CircularProgressIndicator()
                    : const Text('Guardar cambios'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SliderCard extends StatelessWidget {
  final String title;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  const _SliderCard({
    required this.title,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  valueText,
                  style: const TextStyle(
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,

                  ),
                ),
              ],
            ),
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
    );
  }
}