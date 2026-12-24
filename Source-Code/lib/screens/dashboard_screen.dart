import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pet_health_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/pet_card.dart';
import 'onboarding_screen.dart';
import 'passport_screen.dart';
import 'pet_profile_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetHealthProvider>();
    final pets = provider.pets;

    return Scaffold(
      appBar: AppBar(title: const Text('Pet Health Records')),
      body: pets.isEmpty
          ? EmptyState(
              icon: Icons.pets,
              title: 'No pets added yet',
              message:
                  'Add your first pet to track vaccines, deworming, allergies, microchip ID, and generate a shareable Passport PDF.',
              actionLabel: 'Add Pet',
              onAction: () => _openAddPetFlow(context),
              secondaryLabel: 'Load demo pets',
              onSecondaryAction: () => provider.loadDemoData(),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: pets.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final pet = pets[index];
                return PetCard(
                  pet: pet,
                  status: provider.overallStatus(pet.id),
                  hasCriticalAllergy:
                      provider.criticalAllergiesFor(pet.id).isNotEmpty,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PetProfileScreen(petId: pet.id),
                    ),
                  ),
                  onExportPassport: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PassportScreen(initialPetId: pet.id),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddPetFlow(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Pet'),
      ),
    );
  }

  void _openAddPetFlow(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
    );
  }
}
