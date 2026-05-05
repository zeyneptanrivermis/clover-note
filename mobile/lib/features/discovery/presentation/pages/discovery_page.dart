import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/base/base.dart';
import 'package:mobile/shared/ui/domain/note/note.dart';
import '../../../../core/models/user_search_result.dart';
import '../widgets/user_search_card.dart';
import '../../data/user_search_repository.dart';
import '../../data/follow_service.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../navigation/presentation/pages/main_wrapper.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../notes/presentation/providers/note_provider.dart';
import 'package:mobile/shared/ui/widgets/clover_alert.dart';

class DiscoveryPage extends ConsumerStatefulWidget {
  const DiscoveryPage({super.key});

  @override
  ConsumerState<DiscoveryPage> createState() => _DiscoveryPageState();
}

class _DiscoveryPageState extends ConsumerState<DiscoveryPage> {
  final UserSearchRepository _repository = UserSearchRepository();
  final FollowService _followService = FollowService();
  final TextEditingController _searchController = TextEditingController();
  
  List<UserSearchResult> _searchResults = [];
  bool _isLoading = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(noteProvider.notifier).fetchNotes();
    });
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (query.isEmpty) {
        setState(() {
          _searchResults = [];
          _isLoading = false;
        });
        return;
      }

      setState(() => _isLoading = true);
      try {
        final results = await _repository.searchUsers(query);
        setState(() {
          _searchResults = results;
          _isLoading = false;
        });
      } catch (e) {
        setState(() => _isLoading = false);
      }
    });
  }

  Future<void> _handleFollowTap(UserSearchResult user) async {
    print('--- Takip Butonuna Basıldı: ${user.userName} | Status: ${user.followStatus} ---');
    try {
      if (user.followStatus == FollowStatus.none) {
        await _followService.followUser(user.id);
        print('Takip isteği gönderildi.');
      } else if (user.followStatus == FollowStatus.following || user.followStatus == FollowStatus.pending) {
        // Takip ediliyorsa veya istek beklemedeyse geri çek/takibi bırak
        await _followService.unfollowUser(user.id);
        print('Takip/İstek geri çekildi.');
      }
      
      // Gerçek durumu backend'den tekrar çekip güncelle
      final updatedResults = await _repository.searchUsers(_searchController.text);
      print('Arama sonuçları yenilendi.');
      setState(() {
        _searchResults = updatedResults;
      });
    } catch (e) {
      print('TAKİP HATASI: $e');
      if (mounted) {
        CloverAlert.show(
          context,
          title: 'Hata',
          message: 'İşlem başarısız.',
          type: CloverAlertType.error,
        );
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        const SliverPageLayout(),
        // Search
        SliverPadding(
          padding: const EdgeInsets.only(left: 24, right: 24, bottom: 16, top: 0),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.darkSurface
                          : AppColors.n0,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.n950.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      decoration: InputDecoration(
                        hintText: 'Dersleri, hocaları arayın...',
                        hintStyle: TextStyle(
                          color: AppColors.lightBody.withOpacity(0.5),
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.lightPrimary,
                          size: 20,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => _showAdvancedFilters(),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.darkSurface
                          : AppColors.n0,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.lightBorder,
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      color: AppColors.lightPrimary,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),

        // Search Results
        if (_isLoading)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(child: CircularProgressIndicator()),
            ),
          )
        else if (_searchResults.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => UserSearchCard(
                  user: _searchResults[index],
                  onFollowTap: () => _handleFollowTap(_searchResults[index]),
                  onCardTap: () {
                    MainWrapper.globalKey.currentState?.pushPage(
                      ProfilePage(userId: _searchResults[index].id),
                    );
                  },
                ),
                childCount: _searchResults.length,
              ),
            ),
          ),

        if (_searchResults.isNotEmpty)
          const SliverToBoxAdapter(
              child: Divider(height: 48, indent: 24, endIndent: 24)),

        const SliverToBoxAdapter(child: SizedBox(height: 12)),

        // Info Banner
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                border: Border.all(
                  color: AppColors.lightPrimary.withOpacity(0.1),
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.lightPrimary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          color: AppColors.lightSubtle,
                          fontSize: 13,
                          height: 1.4,
                        ),
                        children: [
                          TextSpan(
                            text: 'Şu anda en yüksek puanlı notlar gösteriliyor: ',
                          ),
                          TextSpan(
                            text: 'Bilgisayar Bilimleri',
                            style: TextStyle(
                              color: AppColors.lightPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextSpan(text: ', üniversite: '),
                          TextSpan(
                            text: 'Stanford.',
                            style: TextStyle(
                              color: AppColors.lightPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),

        // Grid
        _buildNotesGrid(),
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
    );
  }

  void _showAdvancedFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AdvancedFiltersSheet(),
    );
  }

  Widget _buildNotesGrid() {
    final noteState = ref.watch(noteProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (noteState.isLoading && noteState.notes.isEmpty) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (noteState.notes.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(48.0),
          child: Center(child: Text('Henüz not bulunamadı.')),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.7,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final note = noteState.notes[index];
            return DiscoveryNoteCard(
              noteId: note.id,
              title: note.title,
              author: note.repositoryName ?? 'Anonim',
              rating: '4.9',
              reviews: note.likeCount.toString(),
              viewCount: note.viewCount.toString(),
              tag: 'DİJİTAL',
              color: AppColors.lightPrimary,
            );
          },
          childCount: noteState.notes.length,
        ),
      ),
    );
  }

  Widget _buildDepartmentChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.lightSubtle),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.lightSubtle,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}









