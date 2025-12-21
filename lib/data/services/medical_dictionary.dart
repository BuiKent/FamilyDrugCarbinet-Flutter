import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../repositories/drug_reference_service.dart';

/// Service for medical terminology and drug dictionary
class MedicalDictionary {
  final DrugReferenceService _drugRef;
  Set<String> _knownDrugs = {};
  bool _isInitialized = false;
  
  MedicalDictionary({DrugReferenceService? drugRef}) 
      : _drugRef = drugRef ?? DrugReferenceService();

  /// Initialize dictionary by loading known drug names from assets
  Future<void> init() async {
    if (_isInitialized) return;
    try {
      final String response = await rootBundle.loadString('assets/data/medicine_names.json');
      final data = await json.decode(response);
      if (data is List) {
        _knownDrugs = data.map((d) => d.toString().toLowerCase()).toSet();
      }
      _isInitialized = true;
    } catch (e) {
      print('Error initializing MedicalDictionary: $e');
    }
  }

  static const Set<String> medicalKeywords = {
    // ... same keywords ...
    // Units
    'mg', 'ml', 'g', 'mcg', 'iu', 'gam', 'viên', 'gói', 'ống', 'chai', 'hộp', 'vỉ',
    // Frequency/Usage
    'lần', 'ngày', 'uống', 'ngậm', 'bôi', 'xịt', 'nhỏ', 'sau', 'trước', 'ăn', 'no', 'đói',
    'sáng', 'trưa', 'chiều', 'tối', 'đêm', 'cách', 'giờ', 'tiếng',
    // Medical entities
    'bác sĩ', 'bs', 'bệnh viện', 'bv', 'phòng khám', 'pk', 'bệnh nhân', 'bn', 'họ tên', 
    'tuổi', 'năm sinh', 'giới tính', 'nam', 'nữ', 'chẩn đoán', 'điều trị', 'kê đơn',
    'số lượng', 'liều dùng', 'cách dùng', 'chỉ định', 'tình trạng', 'tiền sử',
    'địa chỉ', 'điện thoại', 'mã số', 'sổ khám', 'tái khám', 'hẹn',
    'đơn thuốc', 'toa thuốc', 'phiếu khám', 'kết quả',
  };

  /// Check if a word is a known medical keyword
  bool isMedicalKeyword(String word) {
    return medicalKeywords.contains(word.toLowerCase());
  }

  /// Check if a word or phrase exists in the known drug database
  bool isKnownDrug(String text) {
    final lower = text.toLowerCase().trim();
    return _knownDrugs.contains(lower) || _knownDrugs.any((d) => lower.contains(d));
  }

  /// Calculate a "Medical Relevance" score for a piece of text (0.0 to 1.0)
  double calculateMedicalScore(String text) {
    if (text.isEmpty) return 0.0;
    
    final words = text.toLowerCase().split(RegExp(r'[\s,./\-\(\)]+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return 0.0;
    
    int matches = 0;
    for (final word in words) {
      if (isMedicalKeyword(word)) {
        matches++;
      }
    }
    
    // Bonus for known drugs
    double score = matches / words.length;
    if (isKnownDrug(text)) score += 0.5;
    
    return score.clamp(0.0, 1.0);
  }

  /// Try to extract manufacturer/company name from common endings
  String? extractCompany(String text) {
    final companyEndings = [
      'Pharma', 'Pharmaceutical', 'Pharmaceuticals', 'Labs', 'Laboratories', 
      'Pvt Ltd', 'Co Ltd', 'Corp', 'Corporation', 'JSC', 'Inc'
    ];
    
    for (final ending in companyEndings) {
      final index = text.toLowerCase().indexOf(ending.toLowerCase());
      if (index != -1) {
        // Return the whole line or a reasonable portion before the ending
        return text.substring(0, index + ending.length).trim();
      }
    }
    return null;
  }
}
