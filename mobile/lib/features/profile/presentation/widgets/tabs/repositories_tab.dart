import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/enums/visibility_type.dart';
import 'package:mobile/features/repository/domain/entities/repository_entity.dart';
import 'package:mobile/features/repository/presentation/providers/repository_provider.dart';
import 'package:mobile/features/repository/presentation/pages/repository_detail_page.dart';

import 'package:mobile/features/repository/data/repositories/repository_repository_impl.dart';
import 'package:mobile/features/repository/data/datasources/repository_remote_data_source.dart';
import 'package:mobile/core/network/api/dio_client.dart';

class RepositoriesTab extends ConsumerStatefulWidget {
  final bool isDark;
  final String? userId;

  const RepositoriesTab({super.key, required this.isDark, this.userId});

  @override
  ConsumerState<RepositoriesTab> createState() => _RepositoriesTabState();
}

class _RepositoriesTabState extends ConsumerState<RepositoriesTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool _isLoadingOther = false;
  String? _otherError;
  List<RepositoryEntity> _otherRepos = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.userId == null) {
        ref.read(repositoryProvider.notifier).fetchRepositories();
      } else {
        _fetchOtherUserRepos();
      }
    });
  }

  Future<void> _fetchOtherUserRepos() async {
    setState(() {
      _isLoadingOther = true;
      _otherError = null;
    });
    
    final repoImpl = RepositoryRepositoryImpl(
      remoteDataSource: RepositoryRemoteDataSourceImpl(dio: DioClient.instance.dio),
    );
    final result = await repoImpl.getUserRepositories(widget.userId!);
    
    if (mounted) {
      setState(() {
        _isLoadingOther = false;
        result.fold(
          (l) => _otherError = l.message,
          (r) => _otherRepos = r,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final repoState = ref.watch(repositoryProvider);
    final isOther = widget.userId != null;
    final isLoading = isOther ? _isLoadingOther : repoState.isLoading;
    final error = isOther ? _otherError : repoState.repositoriesError;
    final repos = isOther ? _otherRepos : repoState.repositories;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          children: [
            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    error,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.lightSubtle),
                  ),
                ),
              )
            else if (repos.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    'Henüz depo yok.',
                    style: TextStyle(color: AppColors.lightSubtle),
                  ),
                ),
              )
            else
              ...repos.map((repo) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildRepoCard(repo),
                  )),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Color _parseColor(String? hexColor) {
    if (hexColor == null || hexColor.isEmpty) return AppColors.brandPrimary;
    try {
      String hex = hexColor.replaceAll('#', '');
      if (hex.length == 6) hex = 'FF$hex';
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return AppColors.brandPrimary;
    }
  }

  Widget _buildRepoCard(RepositoryEntity repo) {
    final repoColor = _parseColor(repo.color);
    final visibilityLabel = repo.visibility.toDisplayString().toUpperCase();
    final visibilityColor = repo.visibility == VisibilityType.public
        ? const Color(0xFF059669)
        : const Color(0xFF6366F1);
    final visibilityBg = repo.visibility == VisibilityType.public
        ? const Color(0xFFECFDF5)
        : const Color(0xFFEEF2FF);
    final visibilityBorder = repo.visibility == VisibilityType.public
        ? const Color(0xFFD1FAE5)
        : const Color(0xFFC7D2FE);

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RepositoryDetailPage(
            repository: repo,
            isOwnProfile: widget.userId == null,
          ),
        ),
      ),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: widget.isDark ? AppColors.darkSurface : AppColors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: widget.isDark
                ? AppColors.white.withOpacity(0.05)
                : AppColors.lightSurface,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: repoColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: repoColor.withOpacity(0.15)),
              ),
              child: Icon(Icons.folder_copy_rounded, color: repoColor, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          repo.name,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: widget.isDark
                                ? AppColors.white
                                : AppColors.lightHeading,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: visibilityBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: visibilityBorder),
                        ),
                        child: Text(
                          visibilityLabel,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: visibilityColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _buildStat(Icons.description_outlined, '${repo.noteCount} Not'),
                      const SizedBox(width: 16),
                      _buildStat(Icons.group_outlined, '${repo.memberCount} Üye'),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFFCBD5E1), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.lightSubtle, size: 16),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF475569),
          ),
        ),
      ],
    );
  }
}
