import 'package:evos/services/exercise_service.dart';
import 'package:evos/widgets/simple_input.dart';
import 'package:flutter/material.dart';

class CreateExerciseScreen extends StatefulWidget {
  const CreateExerciseScreen({super.key});

  @override
  State<CreateExerciseScreen> createState() => _CreateExerciseScreenState();
}

class _CreateExerciseScreenState extends State<CreateExerciseScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final ExerciseService _exerciseService = ExerciseService();

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) return;

    await _exerciseService.addExercise(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
    );

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear ejercicio'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SimpleInput(
              controller: _nameController,
              label: 'Nombre del ejercicio',
            ),
            const SizedBox(height: 12),
            SimpleInput(
              controller: _descriptionController,
              label: 'Descripción opcional',
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _save,
              child: const Text('Guardar ejercicio'),
            ),
          ],
        ),
      ),
    );
  }
}