import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/entities/pricing_entity.dart';
import '../providers/payment_provider.dart';

Future<void> showPurchaseSheet(
  BuildContext context, {
  required PricingEntity pricing,
  required String resourceTitle,
}) async {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _PurchaseSheetBody(
      isDark: isDark,
      pricing: pricing,
      resourceTitle: resourceTitle,
    ),
  );
}

class _PurchaseSheetBody extends ConsumerWidget {
  final bool isDark;
  final PricingEntity pricing;
  final String resourceTitle;

  const _PurchaseSheetBody({
    required this.isDark,
    required this.pricing,
    required this.resourceTitle,
  });

  Future<void> _startCheckout(BuildContext context, WidgetRef ref) async {
    final successUrl = 'clovernote://payment/success';
    final cancelUrl = 'clovernote://payment/cancel';

    final session = await ref.read(paymentProvider.notifier).createCheckoutSession(
      pricing.resourceType,
      pricing.resourceId,
      successUrl,
      cancelUrl,
    );

    if (session == null) return;

    final uri = Uri.parse(session.checkoutUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(paymentProvider).isLoading;
    final error = ref.watch(paymentProvider).error;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.n900.withOpacity(0.95)
                : AppColors.n0.withOpacity(0.97),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
                color: AppColors.brandPrimary.withOpacity(0.15), width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.n700 : AppColors.n200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              // Icon
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.brandPrimary.withOpacity(0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(Icons.lock_open_rounded,
                    color: AppColors.white, size: 32),
              ),
              const SizedBox(height: 20),
              Text(
                'İçeriğin Kilidi',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.white : AppColors.n900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                resourceTitle,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? AppColors.n400 : AppColors.n500,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 24),
              // Price card
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.n800 : AppColors.n50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? AppColors.n700 : AppColors.n200,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tam Erişim',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppColors.n300 : AppColors.n600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tek seferlik ödeme',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppColors.n500 : AppColors.n400,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      pricing.formattedPrice,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: AppColors.brandPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(
                  error,
                  style: const TextStyle(
                      color: AppColors.errorPrimary, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.brandPrimary.withOpacity(0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: isLoading
                        ? null
                        : () => _startCheckout(context, ref),
                    child: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: AppColors.white),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.shopping_cart_checkout,
                                  color: AppColors.white, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'Satın Al',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: AppColors.white,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Stripe üzerinden güvenli ödeme',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.n500 : AppColors.n400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
