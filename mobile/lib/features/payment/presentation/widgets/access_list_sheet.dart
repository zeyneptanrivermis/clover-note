import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/enums/paid_access_status.dart';
import 'package:mobile/core/enums/paid_resource_type.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../domain/entities/paid_access_entity.dart';
import '../../domain/models/grant_access_request.dart';
import '../providers/payment_provider.dart';

void showAccessListSheet(
  BuildContext context, {
  required PaidResourceType resourceType,
  required String resourceId,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _AccessListSheetBody(
      isDark: isDark,
      resourceType: resourceType,
      resourceId: resourceId,
    ),
  );
}

class _AccessListSheetBody extends ConsumerStatefulWidget {
  final bool isDark;
  final PaidResourceType resourceType;
  final String resourceId;

  const _AccessListSheetBody({
    required this.isDark,
    required this.resourceType,
    required this.resourceId,
  });

  @override
  ConsumerState<_AccessListSheetBody> createState() =>
      _AccessListSheetBodyState();
}

class _AccessListSheetBodyState extends ConsumerState<_AccessListSheetBody> {
  final _userIdCtrl = TextEditingController();
  bool _showGrantForm = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(paymentProvider.notifier).fetchResourceAccessList(
            widget.resourceType,
            widget.resourceId,
          );
    });
  }

  @override
  void dispose() {
    _userIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _grantAccess() async {
    if (_userIdCtrl.text.trim().isEmpty) return;
    final ok = await ref.read(paymentProvider.notifier).grantAccess(
          GrantAccessRequest(
            resourceType: widget.resourceType,
            resourceId: widget.resourceId,
            targetUserId: _userIdCtrl.text.trim(),
          ),
        );
    if (!mounted) return;
    if (ok) {
      _userIdCtrl.clear();
      setState(() => _showGrantForm = false);
      ref.read(paymentProvider.notifier).fetchResourceAccessList(
            widget.resourceType,
            widget.resourceId,
          );
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Erişim verildi.')));
    } else {
      final err = ref.read(paymentProvider).error;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(err ?? 'Bir hata oluştu.')));
    }
  }

  Future<void> _revokeAccess(String accessId) async {
    final ok =
        await ref.read(paymentProvider.notifier).revokeAccess(accessId);
    if (!mounted) return;
    if (!ok) {
      final err = ref.read(paymentProvider).error;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(err ?? 'İptal edilemedi.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final state = ref.watch(paymentProvider);
    final list = state.resourceAccessList;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          padding: EdgeInsets.fromLTRB(
              24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 32),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.n900.withOpacity(0.95)
                : AppColors.n0.withOpacity(0.97),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
                color: AppColors.lightPrimary.withOpacity(0.15), width: 1),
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
              const SizedBox(height: 20),
              Row(
                children: [
                  Text(
                    'Erişim Listesi',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.white : AppColors.n900,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _showGrantForm = !_showGrantForm),
                    icon: Icon(
                      _showGrantForm ? Icons.close : Icons.person_add_alt_1,
                      size: 16,
                      color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                    ),
                    label: Text(
                      _showGrantForm ? 'İptal' : 'Ücretsiz Ver',
                      style: TextStyle(
                        color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (_showGrantForm) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.n800 : AppColors.n50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: isDark ? AppColors.n700 : AppColors.n200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kullanıcı ID',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.n400 : AppColors.n500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _userIdCtrl,
                              style: TextStyle(
                                  color:
                                      isDark ? AppColors.white : AppColors.n900,
                                  fontSize: 13),
                              decoration: InputDecoration(
                                hintText: 'Kullanıcının UUID\'sini girin',
                                hintStyle: TextStyle(
                                    color: isDark
                                        ? AppColors.n600
                                        : AppColors.n400,
                                    fontSize: 13),
                                filled: true,
                                fillColor: isDark ? AppColors.n900 : AppColors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: isDark
                                          ? AppColors.n700
                                          : AppColors.n200),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: isDark
                                          ? AppColors.n700
                                          : AppColors.n200),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: state.isLoading ? null : _grantAccess,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDark
                                  ? AppColors.darkPrimary
                                  : AppColors.lightPrimary,
                              foregroundColor: AppColors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text('Ver',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (state.isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      Icon(Icons.people_outline,
                          size: 40,
                          color: isDark ? AppColors.n600 : AppColors.n400),
                      const SizedBox(height: 12),
                      Text(
                        'Henüz kimse erişim almamış.',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? AppColors.n500 : AppColors.n400,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: list.length,
                    separatorBuilder: (_, __) => Divider(
                      color: isDark ? AppColors.n800 : AppColors.n100,
                      height: 1,
                    ),
                    itemBuilder: (_, i) =>
                        _AccessItem(item: list[i], isDark: isDark,
                            onRevoke: () => _revokeAccess(list[i].id)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccessItem extends StatelessWidget {
  final PaidAccessEntity item;
  final bool isDark;
  final VoidCallback onRevoke;

  const _AccessItem({
    required this.item,
    required this.isDark,
    required this.onRevoke,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (item.status) {
      PaidAccessStatus.purchased => AppColors.brandPrimary,
      PaidAccessStatus.granted => AppColors.n400,
      PaidAccessStatus.refunded => AppColors.errorPrimary,
    };
    final canRevoke = item.status != PaidAccessStatus.refunded;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.status == PaidAccessStatus.purchased
                  ? Icons.credit_card
                  : item.status == PaidAccessStatus.granted
                      ? Icons.card_giftcard
                      : Icons.money_off,
              size: 16,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.resourceTitle ?? item.resourceId,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.white : AppColors.n900,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        item.status.toDisplayString(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ),
                    if (item.amountPaid != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        '${(item.amountPaid! / 100).toStringAsFixed(2)} ${item.currency?.toUpperCase() ?? 'TRY'}',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.n500 : AppColors.n400,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (canRevoke)
            IconButton(
              icon: Icon(Icons.remove_circle_outline,
                  color: AppColors.errorPrimary.withOpacity(0.7), size: 20),
              onPressed: () => _confirmRevoke(context),
              tooltip: 'Erişimi İptal Et',
            ),
        ],
      ),
    );
  }

  void _confirmRevoke(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.n800 : AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Erişimi İptal Et',
          style: TextStyle(
              color: isDark ? AppColors.white : AppColors.n900,
              fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Bu kişinin erişimini iptal etmek istediğinize emin misiniz?',
          style:
              TextStyle(color: isDark ? AppColors.n400 : AppColors.n500),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Vazgeç',
                style: TextStyle(
                    color: isDark ? AppColors.n400 : AppColors.n500)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorPrimary,
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              onRevoke();
            },
            child: const Text('İptal Et',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
