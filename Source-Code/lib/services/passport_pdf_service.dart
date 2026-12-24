import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../extensions/pet_health_extensions.dart';
import '../models/allergy.dart';
import '../models/deworming.dart';
import '../models/medical_record.dart';
import '../models/pet.dart';
import '../models/vaccination.dart';
import '../models/vet_note.dart';

enum PassportMode { boarding, travel, emergency }

class PassportPdfService {
  Future<Uint8List> buildPassport({
    required Pet pet,
    required PassportMode mode,
    required List<VaccinationRecord> vaccinations,
    required List<DewormingRecord> dewormings,
    required List<AllergyRecord> allergies,
    required List<MedicalRecord> history,
    required List<VetNote> vetNotes,
    bool includePrivateNotes = false,
    String? shareUrl,
  }) async {
    final doc = pw.Document();
    final filteredNotes =
        vetNotes.where((n) => includePrivateNotes || !n.isPrivate).toList();
    final qrPayload = (shareUrl ?? pet.microchipNumber ?? '').trim();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (_) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'PET HEALTH PASSPORT — ${mode.name.toUpperCase()}',
                      style: pw.TextStyle(
                        fontSize: 17,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.teal800,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      '${pet.name} • ${pet.species.name.toUpperCase()} • ${pet.breed} • ${pet.ageLabel} • ${pet.weightKg.toStringAsFixed(1)} kg',
                    ),
                    pw.Text(
                      'Microchip: ${pet.formattedMicrochip}${pet.microchipRegistry != null ? ' (${pet.microchipRegistry})' : ''}',
                    ),
                    pw.Text('Owner: ${pet.ownerName} • ${pet.ownerPhone}'),
                    if ((pet.primaryVetName ?? '').isNotEmpty)
                      pw.Text(
                        'Primary Vet: ${pet.primaryVetName} • ${pet.primaryVetPhone ?? ''}',
                      ),
                  ],
                ),
              ),
              if (qrPayload.isNotEmpty) ...[
                pw.SizedBox(width: 12),
                pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: qrPayload,
                  width: 72,
                  height: 72,
                ),
              ],
            ],
          ),
          pw.SizedBox(height: 14),
          if (allergies.isNotEmpty)
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: PdfColors.red50,
                border: pw.Border.all(color: PdfColors.red700),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Text(
                'ALLERGIES: ${allergies.map((a) => '${a.allergen} (${a.severity.label}) - ${a.reaction}').join(' | ')}',
                style: pw.TextStyle(
                  color: PdfColors.red900,
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ),
          pw.SizedBox(height: 14),
          pw.Text(
            'Vaccinations',
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (vaccinations.isEmpty)
            pw.Text('No vaccination records on file.')
          else
            pw.TableHelper.fromTextArray(
              headers: ['Vaccine', 'Date Given', 'Next Due', 'Batch', 'Vet'],
              data: vaccinations
                  .map((v) => [
                        v.vaccineName,
                        v.dateGiven.shortDate,
                        v.nextDueDate.shortDate,
                        v.batchNumber ?? '-',
                        v.vetName,
                      ])
                  .toList(),
            ),
          if (mode != PassportMode.travel && dewormings.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            pw.Text(
              'Deworming History',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: ['Product', 'Date', 'Weight (kg)', 'Dose', 'Next Due'],
              data: dewormings
                  .map((d) => [
                        d.productName,
                        d.dateGiven.shortDate,
                        d.weightKgAtDose.toStringAsFixed(1),
                        d.dosage,
                        d.nextDueDate.shortDate,
                      ])
                  .toList(),
            ),
          ],
          if (mode == PassportMode.emergency && history.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            pw.Text(
              'Medical History',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            ...history.map(
              (m) => pw.Bullet(
                text:
                    '${m.date.shortDate} [${m.category.name.toUpperCase()}] ${m.title}: ${m.summary}',
              ),
            ),
          ],
          if (filteredNotes.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            pw.Text(
              'Vet Notes',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            ...filteredNotes.map(
              (n) => pw.Bullet(
                text: '${n.createdAt.shortDate} (${n.author}): ${n.content}',
              ),
            ),
          ],
          pw.SizedBox(height: 18),
          pw.Divider(),
          pw.Text(
            'Generated on ${DateTime.now().shortDate} by Pet Health Passport.',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ],
      ),
    );

    return doc.save();
  }
}
