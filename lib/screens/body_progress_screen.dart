import 'dart:io';

import 'package:evos/models/body_progress.dart';
import 'package:evos/screens/photo_evolution_screen.dart';
import 'package:evos/services/cloudinary_service.dart';
import 'package:evos/services/progress_service.dart';
import 'package:evos/widgets/body_weight_chart.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class BodyProgressScreen extends StatelessWidget {
  const BodyProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProgressService progressService = ProgressService();

    return Scaffold(
      appBar: AppBar(title: const Text('Peso corporal')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showAddWeightDialog(context, progressService);
        },
        icon: const Icon(Icons.add),
        label: const Text('Añadir peso'),
      ),
      body: StreamBuilder<List<BodyProgress>>(
        stream: progressService.getBodyProgress(),
        builder: (context, snapshot) {
          final progress = snapshot.data ?? [];

          if (progress.isEmpty) {
            return const Center(child: Text('Todavía no hay registros.'));
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: BodyWeightChart(
                    progress: progress,
                    title: 'Evolución del peso',
                    showPhotos: true,
                  ),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Ver evolución por fotos'),
                  subtitle: const Text(
                    'Desliza entre todas tus fotos de progreso',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PhotoEvolutionScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Historial',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ...progress.reversed.map((item) {
                return Card(
                  child: ListTile(
                    leading: item.photoUrl != null && item.photoUrl!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              item.photoUrl!,
                              width: 55,
                              height: 55,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Container(
                            width: 55,
                            height: 55,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.white.withOpacity(0.06),
                            ),
                            child: const Icon(
                              Icons.monitor_weight,
                              color: Colors.white,
                            ),
                          ),
                    title: Text(
                      '${item.weight.toStringAsFixed(1)} kg',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${item.date.day}/${item.date.month}/${item.date.year}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (_) {
                            return AlertDialog(
                              title: const Text('Eliminar registro'),
                              content: Text(
                                '¿Eliminar el registro de ${item.weight.toStringAsFixed(1)} kg?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context, false);
                                  },
                                  child: const Text('Cancelar'),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context, true);
                                  },
                                  child: const Text('Eliminar'),
                                ),
                              ],
                            );
                          },
                        );

                        if (confirm == true) {
                          await progressService.deleteBodyProgress(item.id);
                        }
                      },
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  void _showAddWeightDialog(
    BuildContext context,
    ProgressService progressService,
  ) {
    final TextEditingController controller = TextEditingController();
    final ImagePicker picker = ImagePicker();
    final CloudinaryService cloudinaryService = CloudinaryService();

    File? selectedImage;
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Añadir peso'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: controller,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Peso corporal',
                        suffixText: 'kg',
                      ),
                    ),

                    const SizedBox(height: 16),

                    if (selectedImage != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.file(
                          selectedImage!,
                          height: 130,
                          width: 220,
                          fit: BoxFit.cover,
                        ),
                      ),

                    if (selectedImage != null) const SizedBox(height: 12),

                    OutlinedButton.icon(
                      onPressed: () async {
                        final image = await picker.pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 80,
                        );

                        if (image != null) {
                          setState(() {
                            selectedImage = File(image.path);
                          });
                        }
                      },
                      icon: const Icon(Icons.photo_camera),
                      label: Text(
                        selectedImage == null ? 'Añadir foto' : 'Cambiar foto',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () {
                          Navigator.pop(context);
                        },
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final weight = double.tryParse(
                            controller.text.replaceAll(',', '.'),
                          );

                          if (weight == null) return;

                          setState(() {
                            isSaving = true;
                          });

                          String? photoUrl;

                          if (selectedImage != null) {
                            photoUrl = await cloudinaryService.uploadImage(
                              selectedImage!,
                            );
                          }

                          await progressService.addBodyProgress(
                            weight: weight,
                            photoUrl: photoUrl,
                          );

                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
