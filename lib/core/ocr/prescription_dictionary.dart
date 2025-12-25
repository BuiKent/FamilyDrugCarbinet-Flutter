/// Bilingual dictionary for prescription OCR parsing
/// Provides keywords and patterns for extracting prescription fields in Vietnamese and English
class PrescriptionDictionary {
  static final List<String> _dynamicKnownNames = [];
  
  // CACHE for performance
  static List<String>? _cachedAllNames;
  static Map<String, String>? _normalizedToOriginal;

  static void addKnownDrugNames(List<String> names) {
    _dynamicKnownNames.addAll(names);
    _cachedAllNames = null; // Invalidate cache
    _normalizedToOriginal = null;
  }

  // ==================== PRESCRIPTION FIELD KEYWORDS ====================

  /// Keywords indicating doctor/clinic information
  static const doctorKeywords = [
    // Vietnamese
    "bác sĩ", "bs.", "bs:", "bác sỹ", "bsi", "dr.", "tiến sĩ", "ths.",
    "phòng khám", "pk", "phòng mạch", "bệnh viện", "viện", "trung tâm y tế",
    "bv.", "khoa", "chuyên khoa",
    // English
    "doctor", "dr", "physician", "clinic", "hospital", "medical center",
    "md", "m.d.", "specialist"
  ];

  /// Keywords indicating patient information
  static const patientKeywords = [
    // Vietnamese
    "bệnh nhân", "họ tên", "họ và tên", "tên", "bn:", "bn.", "tuổi", "năm sinh",
    "giới tính", "nam", "nữ", "địa chỉ",
    // English
    "patient", "name", "age", "gender", "male", "female", "address", "dob"
  ];

  /// Keywords indicating prescription date
  static const dateKeywords = [
    // Vietnamese
    "ngày", "ngày khám", "ngày kê đơn", "ngày cấp", "ngày lập",
    // English
    "date", "prescription date", "issued", "written"
  ];

  /// Keywords indicating diagnosis
  static const diagnosisKeywords = [
    // Vietnamese
    "chẩn đoán", "cđ:", "cđ.", "bệnh", "triệu chứng",
    // English
    "diagnosis", "dx:", "dx.", "condition", "symptoms"
  ];

  /// Keywords indicating medication section
  static const medicationSectionKeywords = [
    // Vietnamese
    "thuốc", "đơn thuốc", "rp:", "rp.", "kê đơn", "chỉ định", "liều dùng",
    // English
    "medication", "medicine", "drug", "rx:", "rx.", "prescription"
  ];

  // ==================== DOSAGE & FREQUENCY PATTERNS ====================

  /// Time of day patterns for dosage
  static const timeOfDayPatterns = {
    // Vietnamese
    "sáng": "morning",
    "trưa": "noon",
    "chiều": "afternoon",
    "tối": "evening",
    "đêm": "night",
    "trước ăn": "before_meal",
    "sau ăn": "after_meal",
    "lúc đói": "empty_stomach",
    "trước khi ngủ": "before_sleep",
    // English
    "morning": "morning",
    "noon": "noon",
    "afternoon": "afternoon",
    "evening": "evening",
    "night": "night",
    "before meal": "before_meal",
    "after meal": "after_meal",
    "on empty stomach": "empty_stomach",
    "before bed": "before_sleep",
    "at bedtime": "before_sleep"
  };

  /// Frequency patterns
  static const frequencyPatterns = {
    // Vietnamese
    "ngày 1 lần": 1,
    "ngày 2 lần": 2,
    "ngày 3 lần": 3,
    "ngày 4 lần": 4,
    "1 lần/ngày": 1,
    "2 lần/ngày": 2,
    "3 lần/ngày": 3,
    "4 lần/ngày": 4,
    "mỗi ngày": 1,
    "cách ngày": -1, // every other day
    // English
    "once daily": 1,
    "twice daily": 2,
    "three times daily": 3,
    "four times daily": 4,
    "1x/day": 1,
    "2x/day": 2,
    "3x/day": 3,
    "bid": 2,
    "tid": 3,
    "qid": 4,
    "qd": 1,
    "every other day": -1
  };

  /// Duration patterns
  static const durationPatterns = {
    // Vietnamese
    "ngày": "day",
    "tuần": "week",
    "tháng": "month",
    // English
    "day": "day",
    "days": "day",
    "week": "week",
    "weeks": "week",
    "month": "month",
    "months": "month"
  };

  // ==================== MEDICATION FORM KEYWORDS ====================

  /// Medication forms - keys for lookup, values are display forms
  static const formKeywords = {
    // Tablets
    "viên": "tablet",
    "viên nén": "tablet",
    "tablet": "tablet",
    "tab": "tablet",
    "tabs": "tablet",
    // Capsules
    "viên nang": "capsule",
    "nang mềm": "capsule",
    "capsule": "capsule",
    "caps": "capsule",
    "softgel": "capsule",
    // Syrup
    "siro": "syrup",
    "si-rô": "syrup",
    "syrup": "syrup",
    "suspension": "suspension",
    "hỗn dịch": "suspension",
    // Injection
    "tiêm": "injection",
    "ống tiêm": "injection",
    "injection": "injection",
    "inj": "injection",
    "ampul": "injection",
    // Drops
    "nhỏ mắt": "eye_drops",
    "nhỏ mũi": "nasal_drops",
    "nhỏ tai": "ear_drops",
    "eye drops": "eye_drops",
    "nasal drops": "nasal_drops",
    // Topical
    "kem": "cream",
    "cream": "cream",
    "gel": "gel",
    "mỡ": "ointment",
    "ointment": "ointment",
    // Others
    "gói": "sachet",
    "bột": "powder",
    "sachet": "sachet",
    "powder": "powder",
    "viên sủi": "effervescent",
    "effervescent": "effervescent",
    "thuốc đặt": "suppository",
    "suppository": "suppository",
    "xịt": "spray",
    "spray": "spray",
    "inhaler": "inhaler",
    "hít": "inhaler",
    "miếng dán": "patch",
    "patch": "patch"
  };

  // ==================== COMMON DRUG NAMES & ACTIVE INGREDIENTS ====================

  /// Common active ingredients for scoring matches
  static const commonIngredients = [
    // Pain/Fever
    "paracetamol", "acetaminophen", "ibuprofen", "aspirin", "diclofenac",
    "naproxen", "meloxicam", "celecoxib", "tramadol",
    // Antibiotics
    "amoxicillin", "azithromycin", "ciprofloxacin", "levofloxacin",
    "cephalexin", "cefuroxime", "ceftriaxone", "metronidazole",
    "doxycycline", "clarithromycin", "augmentin", "co-amoxiclav",
    // Stomach
    "omeprazole", "esomeprazole", "pantoprazole", "lansoprazole",
    "ranitidine", "famotidine", "antacid", "loperamide",
    // Allergy
    "cetirizine", "loratadine", "fexofenadine", "diphenhydramine",
    "chlorpheniramine", "desloratadine",
    // Respiratory
    "salbutamol", "albuterol", "budesonide", "fluticasone",
    "montelukast", "dextromethorphan", "guaifenesin", "bromhexine",
    // Cardiovascular
    "amlodipine", "lisinopril", "losartan", "atenolol", "metoprolol",
    "simvastatin", "atorvastatin", "rosuvastatin", "aspirin",
    // Diabetes
    "metformin", "glibenclamide", "gliclazide", "insulin",
    // Vitamins
    "vitamin c", "vitamin d", "vitamin b", "calcium", "iron", "zinc",
    "folic acid", "omega", "diosmectite", "etoricoxib"
  ];

  /// Common brand names mapping to active ingredients
  static const brandToIngredient = {
    // Paracetamol brands
    "panadol": "paracetamol",
    "hapacol": "paracetamol",
    "efferalgan": "paracetamol",
    "tylenol": "paracetamol",
    // Ibuprofen brands
    "advil": "ibuprofen",
    "motrin": "ibuprofen",
    "nurofen": "ibuprofen",
    "brufen": "ibuprofen",
    // Antibiotic brands
    "augmentin": "amoxicillin/clavulanate",
    "zithromax": "azithromycin",
    "cipro": "ciprofloxacin",
    // PPI brands
    "nexium": "esomeprazole",
    "losec": "omeprazole",
    "prilosec": "omeprazole",
    // Allergy brands
    "zyrtec": "cetirizine",
    "claritin": "loratadine",
    "allegra": "fexofenadine",
    "aerius": "desloratadine",
    "areius": "desloratadine", // Common misspelling/OCR misread
    // Respiratory brands
    "ventolin": "salbutamol",
    "singulair": "montelukast",
    "smecta": "diosmectite",
    "arcoxia": "etoricoxib",
    // Blood pressure brands
    "norvasc": "amlodipine",
    "cozaar": "losartan"
  };

  /// Common Vietnamese pharmaceutical manufacturers
  static const manufacturers = [
    "dhg pharma", "dược hậu giang", "pymepharco", "imexpharm",
    "stada", "sanofi", "pfizer", "novartis", "abbott", "bayer",
    "glaxosmithkline", "gsk", "astrazeneca", "roche", "merck",
    "organon", "merck sharp & dohme", "msd",
    "johnson", "traphaco", "hasan", "bidiphar", "pharimexco",
    "danapha", "mediplantex", "pharbaco", "mekophar"
  ];

  // ==================== NOISE PATTERNS ====================

  /// Patterns indicating non-medication text to filter out
  static final noisePatterns = [
    RegExp(r"bảo quản.*°c", caseSensitive: false),
    RegExp(r"để xa tầm tay trẻ em", caseSensitive: false),
    RegExp(r"đọc kỹ hướng dẫn", caseSensitive: false),
    RegExp(r"thuốc kê đơn|rx only", caseSensitive: false),
    RegExp(r"^(www\.|http|\d{10,})", caseSensitive: false),
    RegExp(r"made in|sản xuất tại|xuất xứ", caseSensitive: false),
    RegExp(r"ghi chú|note|lưu ý quan trọng", caseSensitive: false),
    RegExp(r"tái khám|follow.?up|hẹn", caseSensitive: false),
  ];

  // ==================== HELPER FUNCTIONS ====================

  /// Check if text contains doctor-related keywords
  static bool containsDoctorKeyword(String text) {
    final lower = text.toLowerCase();
    return doctorKeywords.any((kw) => lower.contains(kw));
  }

  /// Check if text contains date-related keywords
  static bool containsDateKeyword(String text) {
    final lower = text.toLowerCase();
    return dateKeywords.any((kw) => lower.contains(kw));
  }

  /// Check if text is likely a drug name
  static bool isDrugName(String text) {
    final lower = text.toLowerCase().trim();
    if (lower.length < 3) return false;

    // Check against known ingredients
    if (commonIngredients.any((ing) => lower.contains(ing))) return true;

    // Check against known brands
    if (brandToIngredient.keys.any((brand) => lower.contains(brand))) return true;

    return false;
  }

  /// Get active ingredient from brand name
  static String? getIngredientFromBrand(String brandName) {
    final lower = brandName.toLowerCase().trim();
    for (var entry in brandToIngredient.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    return null;
  }

  /// Check if text matches noise patterns
  static bool isNoise(String text) {
    return noisePatterns.any((p) => p.hasMatch(text));
  }

  /// Extract frequency from text
  static int? extractFrequency(String text) {
    final lower = text.toLowerCase();

    // Check explicit patterns
    for (var entry in frequencyPatterns.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }

    // Check numeric pattern: "X lần" or "X times"
    final numericPattern = RegExp(r"(\d+)\s*(lần|times?)", caseSensitive: false);
    final match = numericPattern.firstMatch(lower);
    if (match != null) {
      return int.tryParse(match.group(1) ?? '');
    }

    return null;
  }

  /// Extract form from text
  static String? extractForm(String text) {
    final lower = text.toLowerCase();
    for (var entry in formKeywords.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    return null;
  }

  /// Calculate match score for a potential drug name
  static int calculateDrugNameScore(String text) {
    final lower = text.toLowerCase().trim();
    var score = 0;

    // Known ingredient: +50
    if (commonIngredients.any((ing) => lower.contains(ing))) score += 50;

    // Known brand: +40
    if (brandToIngredient.keys.any((brand) => lower.contains(brand))) score += 40;

    // Contains strength pattern: +20
    if (RegExp(r"\d+\s*(mg|ml|g|mcg|%|iu)", caseSensitive: false).hasMatch(lower)) score += 20;

    // Contains form keyword: +10
    if (formKeywords.keys.any((kw) => lower.contains(kw))) score += 10;

    // Reasonable length (3-50 chars): +10
    if (lower.length >= 3 && lower.length <= 50) score += 10;

    // Starts with capital letter in original: +5
    if (text.isNotEmpty && text[0].toUpperCase() == text[0] && RegExp(r'[A-Z]').hasMatch(text[0])) {
      score += 5;
    }

    // Contains manufacturer (likely not drug name): -20
    if (manufacturers.any((m) => lower.contains(m))) score -= 20;

    // Is noise: -100
    if (isNoise(text)) score -= 100;

    return score;
  }

  /// Get all known drug names for fuzzy matching
  /// Combines ingredients, brands, common aliases, and dynamic names
  static List<String> getAllKnownDrugNames() {
    if (_cachedAllNames != null) return _cachedAllNames!;

    final names = <String>{};

    // Add common ingredients
    names.addAll(commonIngredients);

    // Add brand names
    names.addAll(brandToIngredient.keys);

    // Add dynamic names
    names.addAll(_dynamicKnownNames);

    // Add common Vietnamese drug names with variants
    names.addAll([
      // Pain/Fever
      "Paracetamol", "Para", "Paracetemol", "Paracetamo",
      "Hapacol", "Hapaco", "Efferalgan", "Effera",
      "Panadol", "Pana", "Tylenol", "Tyle",
      "Ibuprofen", "Ibu", "Ibupro", "Advil",
      "Aspirin", "Aspiri", "ASA",
      "Diclofenac", "Diclo", "Voltaren", "Volta",
      "Meloxicam", "Melo", "Meloxi", "Mobic",
      "Naproxen", "Napro", "Aleve",

      // Antibiotics
      "Amoxicillin", "Amoxi", "Amoxicilin", "Amox", "Amoxycillin",
      "Augmentin", "Augmen", "Amoxiclav", "Clavulin",
      "Azithromycin", "Azithro", "Azi", "Zithromax", "Zithro",
      "Ciprofloxacin", "Cipro", "Ciproflox", "Ciprobay",
      "Levofloxacin", "Levo", "Levoflox", "Tavanic",
      "Cephalexin", "Cepha", "Cefa", "Cefalexin", "Keflex",
      "Cefixime", "Cefix", "Cefixim", "Suprax",
      "Cefuroxime", "Cefuro", "Zinnat", "Zinacef",
      "Ceftriaxone", "Ceftri", "Ceftriaxon", "Rocephin",
      "Clarithromycin", "Clari", "Clarithromy", "Klacid",
      "Erythromycin", "Erythro", "Ery",
      "Doxycycline", "Doxy", "Doxycy",
      "Metronidazole", "Metro", "Metroni", "Flagyl",

      // Digestive
      "Omeprazole", "Ome", "Omepra", "Losec", "Prilosec",
      "Esomeprazole", "Eso", "Esomepra", "Nexium",
      "Pantoprazole", "Panto", "Pantopra", "Protonix",
      "Lansoprazole", "Lanso", "Lansopra", "Prevacid",
      "Domperidone", "Dompe", "Domperi", "Motilium",
      "Loperamide", "Lope", "Lopera", "Imodium",
      "Smecta", "Smec", "Diosmectite",
      "Phosphalugel", "Phosphal", "Phos",
      "Maalox", "Maa",

      // Allergy
      "Cetirizine", "Ceti", "Cetiri", "Zyrtec",
      "Loratadine", "Lora", "Lorata", "Claritin",
      "Fexofenadine", "Fexo", "Fexofena", "Allegra", "Telfast",
      "Desloratadine", "Deslo", "Deslora", "Aerius",
      "Chlorpheniramine", "Chlorphe", "Chlorpheni", "CTM",

      // Blood pressure
      "Amlodipine", "Amlo", "Amlodi", "Norvasc", "Amlor",
      "Losartan", "Losar", "Losa", "Cozaar",
      "Valsartan", "Valsar", "Valsa", "Diovan",
      "Telmisartan", "Telmi", "Telmisar", "Micardis",
      "Perindopril", "Perin", "Perindo", "Coversyl",
      "Enalapril", "Enala", "Enalap", "Vasotec",
      "Bisoprolol", "Biso", "Bisopro", "Concor",
      "Metoprolol", "Meto", "Metopro", "Lopressor",

      // Respiratory
      "Salbutamol", "Salbu", "Salbutamo", "Ventolin", "Albuterol",
      "Bromhexine", "Brom", "Bromhe", "Bisolvon",
      "Ambroxol", "Ambro", "Ambrox", "Mucosolvan",
      "Acetylcysteine", "Acet", "Acetylcy", "NAC", "Mucomyst",
      "Dextromethorphan", "Dextro", "DXM", "Robitussin",
      "Montelukast", "Monte", "Montelu", "Singulair",

      // Vitamins
      "Vitamin C", "Vit C", "VitC", "Ascorbic acid", "Redoxon",
      "Vitamin D", "Vit D", "VitD", "Cholecalciferol", "D3",
      "Vitamin B Complex", "B Complex", "Neurobion", "B1 B6 B12",
      "Calcium", "Cal", "Calci", "Caltrate",
      "Iron", "Fe", "Ferro", "Ferrous",
      "Zinc", "Zn", "Zin"
    ]);

    _cachedAllNames = names.toList();
    return _cachedAllNames!;
  }

  /// Get pre-normalized mapping for high-performance matching
  static Map<String, String> getNormalizedMapping() {
    if (_normalizedToOriginal != null) return _normalizedToOriginal!;

    final originalNames = getAllKnownDrugNames();
    final mapping = <String, String>{};
    
    // Simple normalization consistent with DrugMatcher._normalize
    for (final name in originalNames) {
      final normalized = name.toLowerCase().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').trim();
      if (normalized.isNotEmpty) {
        mapping[normalized] = name;
      }
    }
    
    _normalizedToOriginal = mapping;
    return _normalizedToOriginal!;
  }

  /// Check if name is a known drug name (exact or normalized match)
  static bool isKnownDrugName(String name) {
    final normalized = name.toLowerCase().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').trim();
    final mapping = getNormalizedMapping();
    return mapping.containsKey(normalized);
  }
}
