import 'package:flutter/material.dart';
import '../../data/data.dart';
import '../../data/repositories/parsed_drug_repository.dart';
import '../../theme/app_colors.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../shared/widgets/glass_ui.dart';
import '../../shared/widgets/glass_card.dart';
import '../../core/ocr/prescription_parser.dart';

/// Prescription Review Screen
/// Shows parsed prescription data and allows user to edit/confirm before saving
class PrescriptionReviewScreen extends StatefulWidget {
  const PrescriptionReviewScreen({
    super.key,
    required this.prescription,
  });

  final ParsedPrescription prescription;
  static const routeName = '/prescription/review';

  @override
  State<PrescriptionReviewScreen> createState() => _PrescriptionReviewScreenState();
}

class _PrescriptionReviewScreenState extends State<PrescriptionReviewScreen> {
  late List<ParsedMedication> _medications;

  @override
  void initState() {
    super.initState();
    _medications = List.from(widget.prescription.medications);
  }

  int get _averageConfidence {
    if (_medications.isEmpty) return 0;
    return ((_medications.map((m) => m.confidence).reduce((a, b) => a + b) /
            _medications.length) *
        100)
        .toInt();
  }

  void _deleteMedication(int index) {
    setState(() {
      _medications.removeAt(index);
    });
  }

  Future<void> _saveAll() async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );

    try {
      final medicineRepo = MedicineRepository();
      final drugService = DrugReferenceService();
      final cabinetRepo = CabinetRepository();
      final learningRepo = ParsedDrugRepository();
      
      // Get default cabinet
      final defaultCabinet = await cabinetRepo.getDefault();
      
      int savedCount = 0;
      
      for (final med in _medications) {
        // Try to find matching monograph (using advanced matching logic if needed)
        final monograph = await drugService.getMonographByIngredient(med.activeIngredient ?? med.name);
        
        // Create medicine entry
        final medicine = Medicine(
          name: med.name,
          brandName: med.activeIngredient != null ? med.name : null,
          form: med.form ?? 'Tablet',
          strength: med.strength,
          groupId: 'pain_fever', // Default group, can be smarter later
          monographId: monograph?.id,
          isPrescription: true,
          isForChildren: false,
          notes: med.instructions ?? med.dosageText,
        );
        
        final medicineId = await medicineRepo.insertMedicine(medicine);
        
        // Create inventory entry if cabinet exists
        if (defaultCabinet != null && medicineId > 0) {
          final inventory = InventoryItem(
            medicineId: medicineId,
            cabinetId: defaultCabinet.id!,
            quantity: 1.0,
            unit: med.dosage?.unitType ?? 'box',
            expiryDate: DateTime.now().add(const Duration(days: 365)),
            locationNote: 'From prescription',
          );
          await medicineRepo.insertInventory(inventory);
          
          // Save to learning database
          await learningRepo.upsertParsedDrug(med, language: widget.prescription.detectedLanguage);
          await learningRepo.confirmParsedDrug(med.name);
        }
        
        savedCount++;
      }
      
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved $savedCount medications to cabinet'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.pop(context, _medications);
      }
    } catch (e) {
      debugPrint('Error saving medications: $e');
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return GlassScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Review Prescription',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                // Confidence Banner
                _buildConfidenceBanner(isDark),
                const SizedBox(height: 24),

                // Prescription Info Card
                _buildPrescriptionInfoCard(isDark, textColor),
                const SizedBox(height: 24),

                // Medications Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Medications (${_medications.length})',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.add, size: 20),
                      label: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Medication Cards
                ..._medications.asMap().entries.map((entry) {
                  final index = entry.key;
                  final med = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildMedicationCard(
                      context,
                      med,
                      index + 1,
                      isDark,
                      textColor,
                      onDelete: () => _deleteMedication(index),
                    ),
                  );
                }),

                // Empty state
                if (_medications.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.orange.withValues(alpha: 0.2)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.orange),
                        SizedBox(width: 12),
                        Text('No medications detected'),
                      ],
                    ),
                  ),

                const SizedBox(height: 100),
              ],
            ),
          ),

          // Bottom Action Buttons
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            decoration: BoxDecoration(
              color: (isDark ? Colors.black : Colors.white).withValues(alpha: 0.8),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Retake'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GlassButton(
                    onPressed: _medications.isNotEmpty ? _saveAll : null,
                    text: 'Save All',
                    icon: Icons.save,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfidenceBanner(bool isDark) {
    final confidence = _averageConfidence;
    Color bgColor;
    Color textColor;
    IconData icon;
    String message;

    if (confidence >= 80) {
      bgColor = Colors.green.withValues(alpha: 0.2);
      textColor = Colors.green.shade700;
      icon = Icons.check_circle;
      message = 'High confidence - Ready to save';
    } else if (confidence >= 50) {
      bgColor = Colors.orange.withValues(alpha: 0.2);
      textColor = Colors.orange.shade700;
      icon = Icons.warning;
      message = 'Medium confidence - Please review';
    } else {
      bgColor = Colors.red.withValues(alpha: 0.2);
      textColor = Colors.red.shade700;
      icon = Icons.error;
      message = 'Low confidence - Manual edit recommended';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: textColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Confidence: $confidence%',
                  style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
                ),
                Text(message, style: TextStyle(fontSize: 12, color: textColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrescriptionInfoCard(bool isDark, Color textColor) {
    final prescription = widget.prescription;
    final hasInfo = [
      prescription.doctorName,
      prescription.clinicName,
      prescription.prescriptionDate,
      prescription.expiryDate,
      prescription.patientName,
      prescription.diagnosis,
    ].any((s) => s != null && s.isNotEmpty);

    if (!hasInfo) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Prescription Info',
            style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 8),
          if (prescription.doctorName != null)
            Text('Doctor: ${prescription.doctorName}'),
          if (prescription.clinicName != null)
            Text('Clinic: ${prescription.clinicName}'),
          if (prescription.prescriptionDate != null)
            Text('Date: ${prescription.prescriptionDate}'),
          if (prescription.expiryDate != null)
            Row(
              children: [
                const Icon(Icons.event_busy, size: 16, color: Colors.orange),
                const SizedBox(width: 4),
                Text(
                  'Expiry: ${prescription.expiryDate}',
                  style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          if (prescription.patientName != null)
            Text('Patient: ${prescription.patientName}'),
          if (prescription.diagnosis != null)
            Text('Diagnosis: ${prescription.diagnosis}'),
        ],
      ),
    );
  }

  Widget _buildMedicationCard(
    BuildContext context,
    ParsedMedication med,
    int index,
    bool isDark,
    Color textColor, {
    required VoidCallback onDelete,
  }) {
    final confidenceColor = med.confidence >= 0.8
        ? Colors.green
        : med.confidence >= 0.5
            ? Colors.orange
            : Colors.red;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: med.confidence < 0.5
            ? Border.all(color: Colors.red.withValues(alpha: 0.5), width: 2)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$index',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      med.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    if (med.strength != null)
                      Text(
                        med.strength!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit, size: 20, color: Colors.grey),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                onPressed: onDelete,
              ),
            ],
          ),
          if (med.dosageText != null || med.frequency != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.schedule, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  [med.dosageText, med.frequency].where((s) => s != null).join(' • '),
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ],
          if (med.duration != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.calendar_month, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text('Duration: ${med.duration}', style: const TextStyle(fontSize: 14)),
              ],
            ),
          ],
          if (med.instructions != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.info, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Instructions: ${med.instructions}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: confidenceColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '${(med.confidence * 100).toInt()}%',
                style: TextStyle(fontSize: 12, color: confidenceColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

