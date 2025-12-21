import '../models/models.dart';
import 'medical_dictionary.dart';
import 'medicine_extractor.dart';

/// Data model for extracted prescription information
class PrescriptionData {
  final String? patientName;
  final int? age;
  final String? gender;
  final double? weightKg;
  final DateTime? date;
  final String? doctorName;
  final String? hospital;
  final List<PrescribedMedicine> medicines;

  PrescriptionData({
    this.patientName,
    this.age,
    this.gender,
    this.weightKg,
    this.date,
    this.doctorName,
    this.hospital,
    this.medicines = const [],
  });
}

/// A medicine entry in a prescription
class PrescribedMedicine {
  final String name;
  final String? dosage; // e.g., "1 viên"
  final String? frequency; // e.g., "2 lần/ngày"
  final String? instruction; // e.g., "Uống sau ăn no"

  PrescribedMedicine({
    required this.name,
    this.dosage,
    this.frequency,
    this.instruction,
  });
}

/// Service to parse formal prescriptions from OCR results
class PrescriptionParser {
  final MedicineExtractor _extractor = MedicineExtractor();
  final MedicalDictionary _dictionary = MedicalDictionary();

  // Regex patterns for patient info
  final _namePattern = RegExp(r'(Họ tên|Bệnh nhân|Họ và tên|Họ và tên BN|BN):\s*([A-ZÀÁẢÃẠÂẦẤẨẪẬĂẰẮẲẴẶÈÉẺẼẸÊỀẾỂỄỆÌÍỈĨỊÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢÙÚỦŨỤƯỪỨỬỮỰỲÝỶỸỴ\s]+)', caseSensitive: false);
  final _agePattern = RegExp(r'(Tuổi|Sinh năm|NS):\s*(\d+)', caseSensitive: false);
  final _genderPattern = RegExp(r'(Giới tính|Giới|Phái):\s*(Nam|Nữ)', caseSensitive: false);
  final _weightPattern = RegExp(r'(Cân nặng|Trọng lượng|Weight|CN):\s*(\d+)\s*(kg|kg\.|kí)?', caseSensitive: false);
  
  // Regex for clinical info
  final _doctorPattern = RegExp(r'(Bác sĩ|BS|BS\.|BS\s*Điều\s*trị|BSCK):\s*(.*)', caseSensitive: false);
  final _hospitalPattern = RegExp(r'(Bệnh viện|BV|Phòng khám|PK|Khoa):\s*(.*)', caseSensitive: false);
  final _datePattern = RegExp(r'(Ngày|Kê ngày|Ngày kê đơn):\s*(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})', caseSensitive: false);
  final _dateVietPattern = RegExp(r'Ngày\s*(\d{1,2})\s*tháng\s*(\d{1,2})\s*năm\s*(\d{2,4})', caseSensitive: false);

  /// Parse text blocks into structured PrescriptionData
  Future<PrescriptionData> parse(List<String> textBlocks) async {
    String? patientName;
    int? age;
    String? gender;
    double? weightKg;
    String? doctorName;
    String? hospital;
    DateTime? date;

    final potentialMeds = <PrescribedMedicine>[];

    for (var i = 0; i < textBlocks.length; i++) {
      final line = textBlocks[i].trim();
      if (line.isEmpty) continue;

      // Check for patient name
      final nameMatch = _namePattern.firstMatch(line);
      if (nameMatch != null) patientName = nameMatch.group(2)?.trim();

      // Check for age
      final ageMatch = _agePattern.firstMatch(line);
      if (ageMatch != null) age = int.tryParse(ageMatch.group(2) ?? '');

      // Check for gender
      final genderMatch = _genderPattern.firstMatch(line);
      if (genderMatch != null) gender = genderMatch.group(2)?.trim();

      // Check for weight
      final weightMatch = _weightPattern.firstMatch(line);
      if (weightMatch != null) weightKg = double.tryParse(weightMatch.group(2) ?? '');

      // Check for doctor
      final drMatch = _doctorPattern.firstMatch(line);
      if (drMatch != null) doctorName = drMatch.group(2)?.trim();

      // Check for hospital
      final hospMatch = _hospitalPattern.firstMatch(line);
      if (hospMatch != null) hospital = hospMatch.group(2)?.trim();

      // Check for standard date
      final dMatch = _datePattern.firstMatch(line);
      if (dMatch != null) {
        final day = int.tryParse(dMatch.group(2) ?? '');
        final month = int.tryParse(dMatch.group(3) ?? '');
        var year = int.tryParse(dMatch.group(4) ?? '');
        if (year != null && year < 100) year += 2000;
        if (day != null && month != null && year != null) {
          date = DateTime(year, month, day);
        }
      }

      // Check for Vietnamese-style date: Ngày ... tháng ... năm ...
      final dvMatch = _dateVietPattern.firstMatch(line);
      if (dvMatch != null) {
        final day = int.tryParse(dvMatch.group(1) ?? '');
        final month = int.tryParse(dvMatch.group(2) ?? '');
        var year = int.tryParse(dvMatch.group(3) ?? '');
        if (year != null && year < 100) year += 2000;
        if (day != null && month != null && year != null) {
          date = DateTime(year, month, day);
        }
      }

      // Logic for medicines:
      // Typically on a prescription, a line starting with a number (1., 2...) or 
      // possessing a high medical score might be a medicine.
      final medScore = _dictionary.calculateMedicalScore(line);
      if (medScore > 0.2 || RegExp(r'^\d+[\.\)]').hasMatch(line)) {
        // Use basic extractor to see if we find a drug name match
        final extracted = await _extractor.extract([line]);
        if (extracted.isNotEmpty && extracted.first.isConfident) {
          // Look at the NEXT line for instructions if this one is just the name
          String? instruction;
          if (i + 1 < textBlocks.length) {
            final nextLine = textBlocks[i + 1];
            if (_dictionary.calculateMedicalScore(nextLine) > 0.5) {
              instruction = nextLine.trim();
              i++; // Skip next line as it's part of this med
            }
          }

          potentialMeds.add(PrescribedMedicine(
            name: extracted.first.matchedName ?? extracted.first.rawText,
            instruction: instruction,
          ));
        }
      }
    }

    return PrescriptionData(
      patientName: patientName,
      age: age,
      gender: gender,
      weightKg: weightKg,
      doctorName: doctorName,
      hospital: hospital,
      date: date,
      medicines: potentialMeds,
    );
  }
}
