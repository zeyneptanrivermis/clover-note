import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/repository/domain/entities/repository_entity.dart';
import 'package:mobile/features/repository/presentation/providers/repository_provider.dart';
import 'package:mobile/features/repository/presentation/pages/repository_detail_page.dart';

class HubRepositoriesTab extends ConsumerWidget {
  final bool isDark;
  final String communityId;
  const HubRepositoriesTab({super.key, required this.isDark, required this.communityId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reposAsync = ref.watch(communityRepositoriesFamilyProvider(communityId));

    return reposAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.brandPrimary),
      ),
      error: (e, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: AppColors.grey500),
            const SizedBox(height: 12),
            Text('Depolar yüklenemedi.', style: TextStyle(color: AppColors.grey500)),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => ref.invalidate(communityRepositoriesFamilyProvider(communityId)),
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
      data: (repos) {
        if (repos.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.folder_outlined, size: 64, color: AppColors.grey500),
                const SizedBox(height: 16),
                Text('Henüz depo paylaşılmamış.', style: TextStyle(color: AppColors.grey500)),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(communityRepositoriesFamilyProvider(communityId)),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            itemCount: repos.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildRepoCard(context, repos[index]),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRepoCard(BuildContext context, RepositoryEntity repo) {
    final Color accent = _parseColor(repo.color);
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RepositoryDetailPage(repository: repo, isOwnProfile: false)),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(isDark ? 0.2 : 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.folder, color: accent, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    repo.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.white : AppColors.lightHeading,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (repo.description != null && repo.description!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      repo.description!,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _buildChip(Icons.description_outlined, '${repo.noteCount} not'),
                      const SizedBox(width: 10),
                      _buildChip(Icons.people_outline, '${repo.memberCount} üye'),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 12, color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
          ),
        ),
      ],
    );
  }

  Color _parseColor(String? hex) {
    if (hex == null || hex.isEmpty) return AppColors.brandPrimary;
    try {
      final sanitized = hex.replaceAll('#', '');
      return Color(int.parse('FF$sanitized', radix: 16));
    } catch (_) {
      return AppColors.brandPrimary;
    }
  }
}
