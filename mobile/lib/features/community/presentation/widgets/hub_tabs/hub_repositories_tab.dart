import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/repository/presentation/providers/repository_provider.dart';
import 'package:mobile/features/repository/presentation/pages/repository_detail_page.dart';
import 'package:mobile/shared/ui/domain/note/repo_card.dart';

class HubRepositoriesTab extends ConsumerStatefulWidget {
  final bool isDark;
  final String communityId;
  const HubRepositoriesTab({super.key, required this.isDark, required this.communityId});

  @override
  ConsumerState<HubRepositoriesTab> createState() => _HubRepositoriesTabState();
}

class _HubRepositoriesTabState extends ConsumerState<HubRepositoriesTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(repositoryProvider.notifier).fetchRepositories();
    });
  }

  @override
  Widget build(BuildContext context) {
    final repoState = ref.watch(repositoryProvider);

    if (repoState.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.brandPrimary));
    }

    if (repoState.repositories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_outlined, size: 64, color: AppColors.textTertiary(context).withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              'Henüz depo eklenmemiş.',
              style: TextStyle(color: AppColors.textTertiary(context), fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      itemCount: repoState.repositories.length + 1,
      itemBuilder: (context, index) {
        if (index == repoState.repositories.length) {
          return const SizedBox(height: 120);
        }
        final repo = repoState.repositories[index];
        return RepoCard(
          title: repo.name,
          isPrivate: repo.isPrivate,
          noteCount: repo.noteCount,
          collaborators: const [],
          folderColor: AppColors.brandPrimary,
          repositoryId: repo.id,
          onManage: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RepositoryDetailPage(repository: repo),
            ),
          ),
        );
      },
    );
  }
}
