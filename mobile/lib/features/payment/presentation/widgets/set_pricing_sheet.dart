import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/enums/paid_resource_type.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../domain/entities/pricing_entity.dart';
import '../../domain/models/set_pricing_request.dart';
import '../providers/payment_provider.dart';

void showSetPricingSheet(
  BuildContext context, {
  required PaidResourceType resourceType,
  required String resourceId,
  PricingEntity? existing,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _SetPricingSheetBody(
      isDark: isDark,
      resourceType: resourceType,
      resourceId: resourceId,
      existing: existing,
    ),
  );
}

class _SetPricingSheetBody extends ConsumerStatefulWidget {
  final bool isDark;
  final PaidResourceType resourceType;
  final String resourceId;
  final PricingEntity? existing;

  const _SetPricingSheetBody({
    required this.isDark,
    required this.resourceType,
    required this.resourceId,
    this.existing,
  });

  @override
  ConsumerState<_SetPricingSheetBody> createState() =>
      _SetPricingSheetBodyState();
}

class _SetPricingSheetBodyState extends ConsumerState<_SetPricingSheetBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _priceCtrl;
  late final TextEditingController _stripePriceIdCtrl;
  late final TextEditingController _stripeProductIdCtrl;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _priceCtrl = TextEditingController(
        text: e != null ? (e.unitAmount / 100).toStringAsFixed(2) : '');
    _stripePriceIdCtrl =
        TextEditingController(text: e?.stripePriceId ?? '');
    _stripeProductIdCtrl =
        TextEditingController(text: e?.stripeProductId ?? '');
  }

  @override
  void dispose() {
    _priceCtrl.dispose();
    _stripePriceIdCtrl.dispose();
    _stripeProductIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final amount =
        (double.parse(_priceCtrl.text.replaceAll(',', '.')) * 100).toInt();
    final request = SetPricingRequest(
      resourceType: widget.resourceType,
      resourceId: widget.resourceId,
      stripePriceId: _stripePriceIdCtrl.text.trim(),
      stripeProductId: _stripeProductIdCtrl.text.trim(),
      unitAmount: amount,
    );
    final result =
        await ref.read(paymentProvider.notifier).setPricing(request);
    if (!mounted) return;
    if (result != null) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fiyatlandırma kaydedildi.')),
      );
    } else {
      final err = ref.read(paymentProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err ?? 'Bir hata oluştu.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final isLoading = ref.watch(paymentProvider).isLoading;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.fromLTRB(
              24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 32),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.n900.withOpacity(0.95)
                : AppColors.n0.withOpacity(0.97),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
                color: AppColors.warningPrimary.withOpacity(0.15), width: 1),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.n700 : AppColors.n200,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.warningPrimary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.sell_rounded,
                          color: AppColors.warningPrimary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      widget.existing != null
                          ? 'Fiyatlandırmayı Güncelle'
                          : 'Fiyat Belirle',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.white : AppColors.n900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Stripe dashboard\'dan aldığın bilgileri gir.',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppColors.n400 : AppColors.n500,
                  ),
                ),
                const SizedBox(height: 24),
                _label('Fiyat (TRY)', isDark),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _priceCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(
                      color: isDark ? AppColors.white : AppColors.n900),
                  decoration: _inputDeco('49.90', isDark,
                      prefix: '₺ '),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Fiyat girin';
                    if (double.tryParse(v.replaceAll(',', '.')) == null) {
                      return 'Geçerli bir sayı girin';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.warningPrimary,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.warningPrimary.withOpacity(0.35),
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
                      onPressed: isLoading ? null : _submit,
                      child: isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white),
                            )
                          : const Text(
                              'Kaydet',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: AppColors.white),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text, bool isDark) => Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.n400 : AppColors.n500,
        ),
      );

  InputDecoration _inputDeco(String hint, bool isDark, {String? prefix}) =>
      InputDecoration(
        hintText: hint,
        prefixText: prefix,
        filled: true,
        fillColor: isDark
            ? AppColors.n800.withOpacity(0.6)
            : AppColors.n50,
        hintStyle:
            TextStyle(color: isDark ? AppColors.n600 : AppColors.n400),
        prefixStyle: TextStyle(
            color: isDark ? AppColors.n300 : AppColors.n600,
            fontWeight: FontWeight.w600),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
              color: isDark ? AppColors.n700 : AppColors.n200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
              color: isDark ? AppColors.n700 : AppColors.n200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.warningPrimary),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      );
}
