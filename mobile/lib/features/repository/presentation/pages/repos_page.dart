import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/shared/ui/base/base.dart';
import 'package:mobile/shared/ui/domain/note/note.dart';
import '../providers/repository_provider.dart';
import '../pages/repository_detail_page.dart';
import '../../domain/entities/repository_entity.dart';

class ReposPage extends ConsumerStatefulWidget {
  const ReposPage({super.key});

  @override
  ConsumerState<ReposPage> createState() => _ReposPageState();
}

class _ReposPageState extends ConsumerState<ReposPage> {
  int _currentTabIndex = 0;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(repositoryProvider.notifier).fetchRepositories();
    });
  }

  List<RepositoryEntity> _filterRepos(List<RepositoryEntity> repos) {
    if (_searchQuery.isEmpty) return repos;
    return repos
        .where((r) =>
            r.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (r.description?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
                false))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final repoState = ref.watch(repositoryProvider);

    // Tab 0: Sahip Olduğum (owned) — Tab 1: Paylaşılan (shared/member)
    // The backend returns all repos. Split by tab when currentUserId is available.
    final allRepos = repoState.repositories;
    final tabFiltered = _currentTabIndex == 0
        ? allRepos.where((r) => r.memberCount >= 0).toList() // owned — refine with userId later
        : allRepos.where((r) => r.memberCount > 1).toList(); // shared — has other members
    final displayed = _filterRepos(tabFiltered);

    return Column(
      children: [
        const SizedBox(height: 100),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SearchInput(
            hintText: 'Depolarda ara...',
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: CustomTabSwitcher(
            tabs: const ['Sahip Olduğum', 'Paylaşılan'],
            onTabChanged: (index) => setState(() => _currentTabIndex = index),
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: repoState.isLoading
              ? const Center(child: CircularProgressIndicator())
              : repoState.repositoriesError != null
                  ? Center(
                      child: Text(
                        repoState.repositoriesError!,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : displayed.isEmpty
                      ? const Center(child: Text('Henüz depo yok.'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          physics: const BouncingScrollPhysics(),
                          itemCount: displayed.length + 1,
                          itemBuilder: (context, index) {
                            if (index == displayed.length) {
                              return const SizedBox(height: 120);
                            }
                            final repo = displayed[index];
                            return RepoCard(
                              title: repo.name,
                              isPrivate: repo.isPrivate,
                              noteCount: repo.noteCount,
                              collaborators: const [],
                              folderColor: AppColors.lightPrimary,
                              repositoryId: repo.id,
                              onManage: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      RepositoryDetailPage(repository: repo),
                                ),
                              ),
                            );
                          },
                        ),
        ),
      ],
    );
  }
}
