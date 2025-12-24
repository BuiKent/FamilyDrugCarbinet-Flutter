import 'package:flutter/material.dart';
import '../../core/ocr/prescription_parser.dart';
import '../../theme/app_colors.dart';

/// Dialog to show drug suggestions when OCR confidence is low
class DrugSuggestionDialog extends StatelessWidget {
  final String ocrText;
  final List<ParsedMedication> suggestions;
  final double ocrConfidence;

  const DrugSuggestionDialog({
    super.key,
    required this.ocrText,
    required this.suggestions,
    required this.ocrConfidence,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      backgroundColor: isDark ? Colors.grey[900] : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(Icons.help_outline, color: Colors.orange),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Xác nhận thuốc',
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // OCR result with low confidence
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nhận diện được:',
                  style: TextStyle(
                    fontSize: 12,
                    color: (isDark ? Colors.white : Colors.black87).withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ocrText,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.warning_amber, size: 14, color: Colors.orange),
                    const SizedBox(width: 4),
                    Text(
                      'Độ tin cậy: ${(ocrConfidence * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Có phải một trong những thuốc này không?',
            style: TextStyle(
              fontSize: 14,
              color: (isDark ? Colors.white : Colors.black87).withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 12),
          // Suggestions list
          ...suggestions.map((med) => _buildSuggestionItem(context, med, isDark)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
          child: Text(
            'Không phải',
            style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
          ),
        ),
      ],
    );
  }

  Widget _buildSuggestionItem(BuildContext context, ParsedMedication med, bool isDark) {
    return InkWell(
      onTap: () => Navigator.pop(context, med),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: electricCyan.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: electricCyan.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.medication, color: electricCyan, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    med.name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  if (med.strength != null || med.activeIngredient != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      [med.activeIngredient, med.strength]
                          .where((e) => e != null && e.isNotEmpty)
                          .join(' • '),
                      style: TextStyle(
                        fontSize: 12,
                        color: (isDark ? Colors.white : Colors.black87).withOpacity(0.6),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.check_circle_outline, color: electricCyan, size: 20),
          ],
        ),
      ),
    );
  }
}
