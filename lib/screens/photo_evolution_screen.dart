import 'package:evos/models/body_progress.dart';
import 'package:evos/services/progress_service.dart';
import 'package:flutter/material.dart';

class PhotoEvolutionScreen extends StatelessWidget {
  const PhotoEvolutionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProgressService progressService = ProgressService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Evolución con fotos'),
      ),
      body: StreamBuilder<List<BodyProgress>>(
        stream: progressService.getBodyProgress(),
        builder: (context, snapshot) {
          final progress = snapshot.data ?? [];

          final photos = progress.where((item) {
            return item.photoUrl != null && item.photoUrl!.isNotEmpty;
          }).toList();

          if (photos.isEmpty) {
            return const Center(
              child: Text('Todavía no hay fotos de progreso.'),
            );
          }

          return PageView.builder(
            itemCount: photos.length,
            itemBuilder: (context, index) {
              final item = photos[index];

              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.network(
                          item.photoUrl!,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${item.weight} kg',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${item.date.day}/${item.date.month}/${item.date.year}',
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${index + 1} / ${photos.length}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}