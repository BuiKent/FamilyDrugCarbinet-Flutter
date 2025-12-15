import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../theme/app_colors.dart';

/// About Screen matching SmartRecorder's About UI with i18n
/// Features: App description, QR code with download, bank transfer info, email contact
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const routeName = '/about';

  // Bank transfer info
  static const _bankName = 'Vietcombank';
  static const _accountNumber = '1055988074';
  static const _contactEmail = 'superkent.bui@gmail.com';

  Future<void> _copyAccountNumber(BuildContext context) async {
    final copy = AppLocalizations.of(context)!;
    await Clipboard.setData(const ClipboardData(text: _accountNumber));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: electricCyan),
              const SizedBox(width: 12),
              Text(copy.aboutAccountCopied, style: const TextStyle(color: Colors.white)),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: voidBlack.withValues(alpha: 0.9),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<void> _sendEmail(BuildContext context) async {
    // Use mailto with proper format for Android/iOS
    final uri = Uri(
      scheme: 'mailto',
      path: _contactEmail,
      queryParameters: {
        'subject': 'Contact from Family Drug Carbinet',
      },
    );
    
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        // Fallback: try with simpler mailto
        final simpleUri = Uri.parse('mailto:$_contactEmail');
        await launchUrl(simpleUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open email app: $e')),
        );
      }
    }
  }

  Future<void> _downloadQrCode(BuildContext context) async {
    final copy = AppLocalizations.of(context)!;
    try {
      // Load the QR image from assets
      final byteData = await rootBundle.load('assets/images/qr_donation.jpg');
      final Uint8List bytes = byteData.buffer.asUint8List();
      
      // Get the Pictures directory
      final directory = await getExternalStorageDirectory();
      if (directory == null) throw Exception('Could not access storage');
      
      // Create file path
      final fileName = 'QR_Donation_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = '${directory.path}/$fileName';
      
      // Write file
      final file = File(filePath);
      await file.writeAsBytes(bytes);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: electricCyan),
                const SizedBox(width: 12),
                Expanded(child: Text(copy.aboutQrSaved, style: const TextStyle(color: Colors.white))),
              ],
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: voidBlack.withValues(alpha: 0.9),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? textWhite : lightTextPrimary;
    final subtextColor = isDark ? textGray : lightTextSecondary;

    return GlassScaffold(
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.arrow_back, color: textColor),
                  ),
                  Text(
                    copy.settingsAbout,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  // App Introduction
                  Text(
                    copy.aboutAppTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: electricCyan,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    copy.aboutAppDesc,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Support Call-to-Action (NO heart icon - just text)
                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      copy.aboutSupportCta,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: textColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // QR Code Section with actual image and download button
                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Stack(
                      children: [
                        // QR Image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            'assets/images/qr_donation.jpg',
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                        // Download button at bottom right
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Material(
                            color: Colors.black.withValues(alpha: 0.7),
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () => _downloadQrCode(context),
                              customBorder: const CircleBorder(),
                              child: const Padding(
                                padding: EdgeInsets.all(10),
                                child: Icon(
                                  Icons.download,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Bank Transfer Info (with cyan border)
                  GlassCard(
                    padding: const EdgeInsets.all(24),
                    borderColor: electricCyan.withValues(alpha: 0.5),
                    child: Column(
                      children: [
                        Text(
                          copy.aboutBankTitle,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // Bank Name
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              copy.aboutBankLabel,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: textColor,
                              ),
                            ),
                            Text(
                              _bankName,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Account Number with copy button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              copy.aboutAccountLabel,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: textColor,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  _accountNumber,
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: () => _copyAccountNumber(context),
                                  icon: const Icon(Icons.content_copy, color: electricCyan),
                                  iconSize: 20,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Email Contact
                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    onTap: () => _sendEmail(context),
                    child: Row(
                      children: [
                        const Icon(Icons.email, color: electricCyan, size: 24),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                copy.aboutEmailLabel,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: textColor,
                                ),
                              ),
                              Text(
                                _contactEmail,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: subtextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios, color: subtextColor, size: 16),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Thank You Message
                  Text(
                    copy.aboutThankYou,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: subtextColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // Version
                  Center(
                    child: Text(
                      'Family Drug Carbinet v1.0.0',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: subtextColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
