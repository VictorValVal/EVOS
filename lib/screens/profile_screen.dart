import 'package:evos/models/body_progress.dart';
import 'package:evos/models/user_profile.dart';
import 'package:evos/screens/body_progress_screen.dart';
import 'package:evos/screens/edit_user_profile_screen.dart';
import 'package:evos/screens/exercise_progress_screen.dart';
import 'package:evos/services/auth_service.dart';
import 'package:evos/services/progress_service.dart';
import 'package:evos/services/user_profile_service.dart';
import 'package:evos/widgets/body_weight_chart.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:evos/core/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _bmiText(double bmi) {
    if (bmi < 18.5) return 'Bajo peso';
    if (bmi < 25) return 'Peso normal';
    if (bmi < 30) return 'Sobrepeso';
    return 'Obesidad';
  }

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;
    final ProgressService progressService = ProgressService();
    final UserProfileService userProfileService = UserProfileService();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/images/logo.png', height: 30),
            const SizedBox(width: 10),
            const Text('Perfil'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().signOut();
            },
          ),
        ],
      ),
      body: StreamBuilder<List<BodyProgress>>(
        stream: progressService.getBodyProgress(),
        builder: (context, progressSnapshot) {
          final progress = progressSnapshot.data ?? [];

          final double currentWeight = progress.isNotEmpty
              ? progress.last.weight.toDouble()
              : 0.0;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryBlue,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.08),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                  size: 48,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user?.displayName ?? 'Usuario EVOS',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                user?.email ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 20),
              StreamBuilder<UserProfile?>(
                stream: userProfileService.getProfile(),
                builder: (context, profileSnapshot) {
                  final profile = profileSnapshot.data;

                  if (profile == null) {
                    return const SizedBox.shrink();
                  }

                  final double bmi = currentWeight > 0
                      ? profile.calculateBmi(currentWeight)
                      : 0.0;

                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(
                        '${profile.age} años · ${profile.height.round()} cm',
                      ),
                      subtitle: currentWeight > 0
                          ? Text(
                              'Peso actual: ${currentWeight.toStringAsFixed(1)} kg · IMC: ${bmi.toStringAsFixed(1)} (${_bmiText(bmi)})',
                            )
                          : const Text('Añade peso para calcular el IMC.'),
                      trailing: const Icon(Icons.edit),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                EditUserProfileScreen(profile: profile),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BodyProgressScreen(),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.monitor_weight,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Peso corporal',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Pulsa para ver evolución, fotos y estadísticas',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.white,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        BodyWeightChart(
                          progress: progress,
                          title: 'Evolución general',
                          showPhotos: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.show_chart),
                  title: const Text('Gráficas por ejercicio'),
                  subtitle: const Text('Ver evolución de cada ejercicio'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ExerciseProgressScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
