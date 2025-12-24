import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/glass_scaffold.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../data/services/billing_service.dart';

/// Premium Screen - Built with UI/UX Pro Max Design Intelligence
/// 
/// Using GlassCard components that follow exact specifications:
/// - Glassmorphism: blur 15px, rgba white 0.15, border 1px
/// - Vibrant colors: Electric Blue, Neon Purple, Electric Orange
/// - Shimmer effects on CTA
/// - Smooth animations (150-300ms ease-out)
class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  static const routeName = '/premium';

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen>
    with TickerProviderStateMixin {
  late AnimationController _entryController;
  late AnimationController _shimmerController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    
    // Entry animation (UI Pro Max: 150-300ms ease-out)
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOut,
    ));

    // Shimmer for header
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();

    _entryController.forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = AppLocalizations.of(context)!;
    final appState = AppStateScope.of(context);
    final isPremium = appState.isPremium;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtextColor = isDark ? Colors.white70 : Colors.black54;

    return GlassScaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Premium Header with shimmer crown
            _buildHeader(context, isDark, textColor),

            // Content
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: isPremium
                      ? _ThankYouContent(
                          copy: copy,
                          textColor: textColor,
                          subtextColor: subtextColor,
                          isDark: isDark,
                        )
                      : _PurchaseContent(
                          copy: copy,
                          textColor: textColor,
                          subtextColor: subtextColor,
                          isDark: isDark,
                          isLoading: _isLoading,
                          onPurchase: () async {
                            setState(() => _isLoading = true);
                            try {
                              await BillingService.instance.buyPremium();
                            } finally {
                              if (mounted) setState(() => _isLoading = false);
                            }
                          },
                          onRestore: () async {
                            setState(() => _isLoading = true);
                            try {
                              await BillingService.instance.restorePurchases();
                            } finally {
                              if (mounted) setState(() => _isLoading = false);
                            }
                          },
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark, Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.arrow_back, color: textColor),
          ),
          const SizedBox(width: 8),
          // Animated Crown
          AnimatedBuilder(
            animation: _shimmerController,
            builder: (context, child) {
              return ShaderMask(
                shaderCallback: (bounds) {
                  return LinearGradient(
                    colors: const [
                      ProColors.electricOrange,
                      ProColors.gold,
                      ProColors.electricOrange,
                    ],
                    stops: [
                      0.0,
                      _shimmerController.value,
                      1.0,
                    ],
                  ).createShader(bounds);
                },
                child: const Icon(
                  Icons.workspace_premium,
                  color: Colors.white,
                  size: 32,
                ),
              );
            },
          ),
          const SizedBox(width: 8),
          // Gradient Title
          ShaderMask(
            shaderCallback: (bounds) {
              return LinearGradient(
                colors: isDark
                    ? const [ProColors.electricOrange, ProColors.gold]
                    : [Colors.orange.shade700, ProColors.electricOrange],
              ).createShader(bounds);
            },
            child: Text(
              'Premium',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Purchase UI
class _PurchaseContent extends StatelessWidget {
  const _PurchaseContent({
    required this.copy,
    required this.textColor,
    required this.subtextColor,
    required this.isDark,
    required this.isLoading,
    required this.onPurchase,
    required this.onRestore,
  });

  final AppLocalizations copy;
  final Color textColor;
  final Color subtextColor;
  final bool isDark;
  final bool isLoading;
  final VoidCallback onPurchase;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    // UI Pro Max vibrant colors
    final benefits = [
      (copy.benefitNoAdsTitle, copy.benefitNoAdsDesc, Icons.block, ProColors.electricCyan),
      (copy.benefitUnlimitedTitle, copy.benefitUnlimitedDesc, Icons.all_inclusive, ProColors.neonPurple),
      (copy.benefitPriorityTitle, copy.benefitPriorityDesc, Icons.rocket_launch, ProColors.electricOrange),
      (copy.benefitSupportTitle, copy.benefitSupportDesc, Icons.favorite, ProColors.vividPink),
    ];

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: [
        // Social Proof
        _SocialProofRow(subtextColor: subtextColor),
        const SizedBox(height: 24),

        // Unlock Text
        Text(
          copy.premiumUnlock,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),

        // 2x2 Feature Grid using GlassFeatureCard
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 1.0,
          ),
          itemCount: benefits.length,
          itemBuilder: (context, index) {
            final b = benefits[index];
            return GlassFeatureCard(
              icon: b.$3,
              title: b.$1,
              description: b.$2,
              accentColor: b.$4,
            );
          },
        ),
        const SizedBox(height: 28),

        // Pricing Card
        GlassCard(
          padding: const EdgeInsets.all(28),
          borderColor: ProColors.electricOrange.withValues(alpha: 0.5),
          child: Column(
            children: [
              // Best Value Badge
              const GlassBadge(
                text: 'BEST VALUE',
                icon: Icons.star,
                primaryColor: ProColors.electricOrange,
                secondaryColor: ProColors.gold,
              ),
              const SizedBox(height: 18),

              Text(
                copy.premiumLifetime,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
              ),
              const SizedBox(height: 14),

              // Price with strikethrough
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$9.99',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: subtextColor,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: subtextColor,
                        ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '\$4.99',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: ProColors.electricOrange,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              Text(
                copy.premiumOneTime,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: subtextColor,
                    ),
              ),
              const SizedBox(height: 8),

              Text(
                '50% OFF - Limited Time!',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Colors.green.shade400,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 24),

              // CTA Button
              SizedBox(
                width: double.infinity,
                child: GlassButton(
                  onPressed: isLoading ? null : onPurchase,
                  text: isLoading ? 'Loading...' : copy.premiumBuyNow,
                  icon: Icons.lock_open,
                  containerColor: ProColors.electricOrange,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Restore Purchases
        Center(
          child: TextButton(
            onPressed: isLoading ? null : onRestore,
            child: Text(
              copy.premiumRestore,
              style: TextStyle(
                color: isDark ? ProColors.electricCyan : Colors.blue.shade700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 100),
      ],
    );
  }
}

/// Social Proof Row
class _SocialProofRow extends StatelessWidget {
  const _SocialProofRow({required this.subtextColor});

  final Color subtextColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < 5; i++)
          const Icon(Icons.star, color: ProColors.gold, size: 16),
        const SizedBox(width: 8),
        Text(
          'Trusted by 10,000+ users',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: subtextColor,
              ),
        ),
      ],
    );
  }
}

/// Thank You UI
class _ThankYouContent extends StatelessWidget {
  const _ThankYouContent({
    required this.copy,
    required this.textColor,
    required this.subtextColor,
    required this.isDark,
  });

  final AppLocalizations copy;
  final Color textColor;
  final Color subtextColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: [
        const SizedBox(height: 50),

        // Thank You Card
        GlassCard(
          padding: const EdgeInsets.all(32),
          borderColor: ProColors.electricCyan.withValues(alpha: 0.5),
          child: Column(
            children: [
              // Verified Icon with glow
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      ProColors.electricCyan.withValues(alpha: 0.3),
                      ProColors.electricCyan.withValues(alpha: 0.1),
                    ],
                  ),
                ),
                child: const Icon(
                  Icons.verified,
                  color: ProColors.electricCyan,
                  size: 60,
                ),
              ),
              const SizedBox(height: 24),

              // Gradient Thank You text
              ShaderMask(
                shaderCallback: (bounds) {
                  return const LinearGradient(
                    colors: [ProColors.electricCyan, ProColors.neonPurple],
                  ).createShader(bounds);
                },
                child: Text(
                  copy.premiumThankYou,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                ),
              ),
              const SizedBox(height: 12),

              Text(
                copy.premiumUnlocked,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: textColor,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              Text(
                copy.premiumEnjoy,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: subtextColor,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),

              const Divider(),
              const SizedBox(height: 20),

              // Feature chips
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  _FeatureChip(
                    icon: Icons.block,
                    label: 'No Ads',
                    color: ProColors.electricCyan,
                    isDark: isDark,
                  ),
                  _FeatureChip(
                    icon: Icons.all_inclusive,
                    label: 'Unlimited',
                    color: ProColors.neonPurple,
                    isDark: isDark,
                  ),
                  _FeatureChip(
                    icon: Icons.speed,
                    label: 'Fast',
                    color: ProColors.electricOrange,
                    isDark: isDark,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 100),
      ],
    );
  }
}

/// Feature Chip
class _FeatureChip extends StatelessWidget {
  const _FeatureChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: color.withValues(alpha: isDark ? 0.15 : 0.1),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
