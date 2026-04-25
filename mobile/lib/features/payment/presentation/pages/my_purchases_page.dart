import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/enums/paid_access_status.dart';
import 'package:mobile/core/enums/paid_resource_type.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import '../../domain/entities/paid_access_entity.dart';
import '../providers/payment_provider.dart';

class MyPurchasesPage extends ConsumerStatefulWidget {
  const MyPurchasesPage({super.key});

  @override
  ConsumerState<MyPurchasesPage> createState() => _MyPurchasesPageState();
}

class _MyPurchasesPageState extends ConsumerState<MyPurchasesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(paymentProvider.notifier).fetchMyAccessList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final state = ref.watch(paymentProvider);

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: const CustomAppBar(title: 'Satın Alınanlar'),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? _ErrorView(
                  message: state.error!,
                  onRetry: () => ref
                      .read(paymentProvider.notifier)
                      .fetchMyAccessList(),
                )
              : state.myAccessList.isEmpty
                  ? _EmptyView(isDark: isDark)
                  : RefreshIndicator(
                      onRefresh: () => ref
                          .read(paymentProvider.notifier)
                          .fetchMyAccessList(),
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                        physics: const BouncingScrollPhysics(),
                        itemCount: state.myAccessList.length,
                        itemBuilder: (_, i) => _PurchaseCard(
                          item: state.myAccessList[i],
                          isDark: isDark,
                        ),
                      ),
                    ),
    );
  }
}

class _PurchaseCard extends StatelessWidget {
  final PaidAccessEntity item;
  final bool isDark;

  const _PurchaseCard({required this.item, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (item.status) {
      PaidAccessStatus.purchased => AppColors.brandPrimary,
      PaidAccessStatus.granted => AppColors.n400,
      PaidAccessStatus.refunded => AppColors.errorPrimary,
    };

    final typeIcon = item.resourceType == PaidResourceType.note
        ? Icons.description_rounded
        : Icons.folder_rounded;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder.withOpacity(0.5)
              : AppColors.lightBorder.withOpacity(0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(typeIcon, color: statusColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.resourceTitle ??
                      (item.resourceType == PaidResourceType.note
                          ? 'Not'
                          : 'Depo'),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.status.toDisplayString(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.n800 : AppColors.n100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.resourceType.toDisplayString(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.n400 : AppColors.n500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.access_time,
                        size: 12,
                        color: isDark ? AppColors.n500 : AppColors.n400),
                    const SizedBox(width: 4),
                    Text(
                      '${item.grantedAt.day}/${item.grantedAt.month}/${item.grantedAt.year}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.n500 : AppColors.n400,
                      ),
                    ),
                    if (item.amountPaid != null) ...[
                      const Spacer(),
                      Text(
                        '${(item.amountPaid! / 100).toStringAsFixed(2)} ${item.currency?.toUpperCase() ?? 'TRY'}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppColors.darkPrimary
                              : AppColors.lightPrimary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final bool isDark;
  const _EmptyView({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.brandPrimary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.shopping_bag_outlined,
                  size: 36, color: AppColors.brandPrimary),
            ),
            const SizedBox(height: 20),
            Text(
              'Henüz satın alma yok',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.white : AppColors.n900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Satın aldığın içerikler burada görünecek.',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? AppColors.n500 : AppColors.n400,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(message,
              style: const TextStyle(color: AppColors.errorPrimary)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: onRetry, child: const Text('Tekrar Dene')),
        ],
      ),
    );
  }
}
