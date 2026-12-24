import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../extensions/pet_health_extensions.dart';
import '../models/allergy.dart';
import '../models/deworming.dart';
import '../models/medical_record.dart';
import '../models/vaccination.dart';
import '../models/vet_note.dart';
import '../providers/pet_health_provider.dart';
import '../services/attachment_service.dart';
import '../services/vaccine_templates.dart';
import '../theme/app_theme.dart';
import '../widgets/allergy_banner.dart';
import '../widgets/timeline_tile.dart';
import 'passport_screen.dart';

class PetProfileScreen extends StatelessWidget {
  final String petId;
  const PetProfileScreen({super.key, required this.petId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetHealthProvider>();
    final pet = provider.petById(petId);
    if (pet == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Pet Profile')),
        body: const Center(child: Text('Pet not found.')),
      );
    }

    final vaccines = provider.vaccinesFor(petId);
    final dewormings = provider.dewormingsFor(petId);
    final history = provider.historyFor(petId);
    final allergies = provider.allergiesFor(petId);
    final notes = provider.vetNotesFor(petId);

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(pet.name),
          actions: [
            IconButton(
              tooltip: 'Export Passport PDF',
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PassportScreen(initialPetId: pet.id),
                ),
              ),
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Vaccinations'),
              Tab(text: 'Deworming'),
              Tab(text: 'Medical'),
              Tab(text: 'Allergies'),
              Tab(text: 'Vet Notes'),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${pet.breed} • ${pet.ageLabel} • ${pet.weightKg.toStringAsFixed(1)} kg',
                  ),
                  Text('Microchip: ${pet.formattedMicrochip}'),
                  if (allergies.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    AllergyBanner(allergies: allergies),
                  ],
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: TabBarView(
                children: [
                  _buildVaccinationsTab(context, provider, pet.id, vaccines),
                  _buildDewormingTab(context, provider, pet.id, pet.weightKg, dewormings),
                  _buildMedicalTab(context, provider, pet.id, history),
                  _buildAllergiesTab(context, provider, pet.id, allergies),
                  _buildVetNotesTab(context, provider, pet.id, notes),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVaccinationsTab(
    BuildContext context,
    PetHealthProvider provider,
    String petId,
    List<VaccinationRecord> items,
  ) {
    final pet = provider.petById(petId)!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Add Vaccine'),
            onPressed: () => _showAddVaccineSheet(
              context,
              provider,
              petId,
              VaccineTemplates.forSpecies(pet.species),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No vaccinations recorded yet.')),
          )
        else
          ...items.map(
            (v) => Card(
              child: TimelineTile(
                date: v.dateGiven,
                title: '${v.vaccineName} (${v.statusLabel})',
                subtitle:
                    'Next due ${v.nextDueDate.shortDate} • ${v.vetName}${v.batchNumber != null ? ' • Batch ${v.batchNumber}' : ''}',
                icon: Icons.vaccines,
                accentColor: v.status.color,
                hasAttachment: v.certificatePath != null,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDewormingTab(
    BuildContext context,
    PetHealthProvider provider,
    String petId,
    double weightKg,
    List<DewormingRecord> items,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Add Deworming'),
            onPressed: () =>
                _showAddDewormingSheet(context, provider, petId, weightKg),
          ),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No deworming records yet.')),
          )
        else
          ...items.map(
            (d) => Card(
              child: TimelineTile(
                date: d.dateGiven,
                title: d.productName,
                subtitle:
                    '${d.dosage} @ ${d.weightKgAtDose.toStringAsFixed(1)} kg • Next due ${d.nextDueDate.shortDate}',
                icon: Icons.medication,
                accentColor: d.status.color,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMedicalTab(
    BuildContext context,
    PetHealthProvider provider,
    String petId,
    List<MedicalRecord> items,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Add Entry'),
            onPressed: () => _showAddMedicalSheet(context, provider, petId),
          ),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No medical history entries yet.')),
          )
        else
          ...items.map(
            (m) => Card(
              child: TimelineTile(
                date: m.date,
                title: '${m.title} (${m.category.name})',
                subtitle: m.summary,
                icon: Icons.medical_services_outlined,
                accentColor: AppColors.seed,
                hasAttachment: m.attachmentPath != null,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAllergiesTab(
    BuildContext context,
    PetHealthProvider provider,
    String petId,
    List<AllergyRecord> items,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Add Allergy'),
            onPressed: () => _showAddAllergySheet(context, provider, petId),
          ),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No allergies recorded.')),
          )
        else
          ...items.map(
            (a) => Card(
              child: ListTile(
                leading: Icon(
                  Icons.warning_amber_rounded,
                  color: a.severity.badgeColor,
                ),
                title: Text('${a.allergen} (${a.severity.label})'),
                subtitle: Text(
                  '${a.reaction}${a.emergencyAction != null ? '\nAction: ${a.emergencyAction}' : ''}',
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildVetNotesTab(
    BuildContext context,
    PetHealthProvider provider,
    String petId,
    List<VetNote> items,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Add Note'),
            onPressed: () => _showAddVetNoteSheet(context, provider, petId),
          ),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No vet notes yet.')),
          )
        else
          ...items.map(
            (n) => Card(
              child: ListTile(
                leading: Icon(
                  n.isPrivate ? Icons.lock_outline : Icons.notes,
                  color: n.isPrivate ? AppColors.dueSoon : AppColors.seed,
                ),
                title: Text(n.content),
                subtitle: Text(
                  '${n.createdAt.shortDate} • ${n.author}${n.isPrivate ? ' • Private' : ''}',
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _showAddVaccineSheet(
    BuildContext context,
    PetHealthProvider provider,
    String petId,
    List<VaccineTemplate> templates,
  ) async {
    final nameCtrl = TextEditingController(
      text: templates.isNotEmpty ? templates.first.name : '',
    );
    final batchCtrl = TextEditingController();
    final vetCtrl = TextEditingController();
    final daysCtrl = TextEditingController(
      text: templates.isNotEmpty
          ? templates.first.defaultBoosterDays.toString()
          : '365',
    );
    String? certPath;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add Vaccination',
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Vaccine name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: batchCtrl,
                decoration: const InputDecoration(labelText: 'Batch / lot #'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: vetCtrl,
                decoration: const InputDecoration(labelText: 'Vet name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: daysCtrl,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Booster interval (days)'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                icon: const Icon(Icons.upload_file),
                label: const Text('Attach certificate (PDF/JPG/PNG)'),
                onPressed: () async {
                  certPath =
                      await AttachmentService().pickAndSaveCertificate(petId);
                },
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () async {
                  final now = DateTime.now();
                  final days = int.tryParse(daysCtrl.text.trim()) ?? 365;
                  await provider.addVaccination(
                    VaccinationRecord(
                      id: const Uuid().v4(),
                      petId: petId,
                      vaccineName: nameCtrl.text.trim(),
                      dateGiven: now,
                      nextDueDate: now.add(Duration(days: days)),
                      batchNumber: batchCtrl.text.trim().isEmpty
                          ? null
                          : batchCtrl.text.trim(),
                      vetName: vetCtrl.text.trim().isEmpty
                          ? 'Clinic Vet'
                          : vetCtrl.text.trim(),
                      certificatePath: certPath,
                    ),
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save Vaccination'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddDewormingSheet(
    BuildContext context,
    PetHealthProvider provider,
    String petId,
    double weightKg,
  ) async {
    final productCtrl = TextEditingController();
    final dosageCtrl = TextEditingController(text: '1 tablet');
    final freqCtrl = TextEditingController(text: '90');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add Deworming', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              controller: productCtrl,
              decoration: const InputDecoration(labelText: 'Product name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: dosageCtrl,
              decoration: const InputDecoration(labelText: 'Dosage'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: freqCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Repeat every (days)'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () async {
                final days = int.tryParse(freqCtrl.text.trim()) ?? 90;
                await provider.addDeworming(
                  DewormingRecord.autoDue(
                    id: const Uuid().v4(),
                    petId: petId,
                    productName: productCtrl.text.trim(),
                    dateGiven: DateTime.now(),
                    weightKgAtDose: weightKg,
                    dosage: dosageCtrl.text.trim(),
                    frequencyDays: days,
                  ),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save Deworming'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddMedicalSheet(
    BuildContext context,
    PetHealthProvider provider,
    String petId,
  ) async {
    final titleCtrl = TextEditingController();
    final summaryCtrl = TextEditingController();
    MedicalCategory category = MedicalCategory.visit;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add Medical Entry',
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              DropdownButtonFormField<MedicalCategory>(
                value: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: MedicalCategory.values
                    .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModalState(() => category = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: summaryCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Summary'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () async {
                  await provider.addMedicalRecord(
                    MedicalRecord(
                      id: const Uuid().v4(),
                      petId: petId,
                      category: category,
                      title: titleCtrl.text.trim(),
                      date: DateTime.now(),
                      summary: summaryCtrl.text.trim(),
                    ),
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save Entry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddAllergySheet(
    BuildContext context,
    PetHealthProvider provider,
    String petId,
  ) async {
    final allergenCtrl = TextEditingController();
    final reactionCtrl = TextEditingController();
    final actionCtrl = TextEditingController();
    AllergySeverity severity = AllergySeverity.moderate;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add Allergy', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                controller: allergenCtrl,
                decoration: const InputDecoration(labelText: 'Allergen'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<AllergySeverity>(
                value: severity,
                decoration: const InputDecoration(labelText: 'Severity'),
                items: AllergySeverity.values
                    .map((s) => DropdownMenuItem(value: s, child: Text(s.name)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModalState(() => severity = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: reactionCtrl,
                decoration: const InputDecoration(labelText: 'Reaction'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: actionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Emergency action (optional)',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () async {
                  await provider.addAllergy(
                    AllergyRecord(
                      id: const Uuid().v4(),
                      petId: petId,
                      allergen: allergenCtrl.text.trim(),
                      severity: severity,
                      reaction: reactionCtrl.text.trim(),
                      emergencyAction: actionCtrl.text.trim().isEmpty
                          ? null
                          : actionCtrl.text.trim(),
                    ),
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save Allergy'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddVetNoteSheet(
    BuildContext context,
    PetHealthProvider provider,
    String petId,
  ) async {
    final authorCtrl = TextEditingController(text: 'Vet');
    final contentCtrl = TextEditingController();
    bool isPrivate = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add Vet Note', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                controller: authorCtrl,
                decoration: const InputDecoration(labelText: 'Author'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: contentCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Note'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Private (hide from Boarding/Travel PDF)'),
                value: isPrivate,
                onChanged: (v) => setModalState(() => isPrivate = v),
              ),
              FilledButton(
                onPressed: () async {
                  await provider.addVetNote(
                    VetNote(
                      id: const Uuid().v4(),
                      petId: petId,
                      createdAt: DateTime.now(),
                      author: authorCtrl.text.trim().isEmpty
                          ? 'Vet'
                          : authorCtrl.text.trim(),
                      content: contentCtrl.text.trim(),
                      isPrivate: isPrivate,
                    ),
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save Note'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
