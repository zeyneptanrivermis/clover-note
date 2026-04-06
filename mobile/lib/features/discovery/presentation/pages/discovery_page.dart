import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/base/base.dart';
import 'package:mobile/shared/ui/domain/note/note.dart';
import '../../../../core/models/user_search_result.dart';
import '../widgets/user_search_card.dart';
import '../../data/user_search_repository.dart';
import '../../data/follow_service.dart';
import '../../../profile/presentation/pages/profile_page.dart';
<<<<<<< Updated upstream
import 'package:mobile/shared/ui/layout/layout.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';
=======
import '../../../navigation/presentation/pages/main_wrapper.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
>>>>>>> Stashed changes
import 'dart:async';

class DiscoveryPage extends StatefulWidget {
  const DiscoveryPage({super.key});

  @override
  State<DiscoveryPage> createState() => _DiscoveryPageState();
}

class _DiscoveryPageState extends State<DiscoveryPage> {
  final UserSearchRepository _repository = UserSearchRepository();
  final FollowService _followService = FollowService();
  final TextEditingController _searchController = TextEditingController();
  
  List<UserSearchResult> _searchResults = [];
  bool _isLoading = false;
  Timer? _debounce;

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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('İşlem başarısız: $e')),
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
<<<<<<< Updated upstream
        const SliverPageLayout(),
=======
        const SliverAppBarSpacer(),
>>>>>>> Stashed changes
        // Search
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverToBoxAdapter(
            child: SearchInput(
              controller: _searchController,
              hintText: 'Dersleri, hocaları arayın...',
              onChanged: _onSearchChanged,
              onFilterTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: AppColors.transparent,
                  builder: (context) => const AdvancedFiltersSheet(),
                );
              },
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

        // Universities Section
        const SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(title: 'ÜNİVERSİTELER'),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        SliverToBoxAdapter(
          child: FilterChipList(
            filters: const [
              'Stanford University',
              'MIT',
              'Harvard',
              'UCLA',
              'Oxford',
            ],
            onSelected: (val) {},
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),

        // Departments Section
        const SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(title: 'BÖLÜMLER'),
          ),
        ),
        SliverPageLayout(),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
                _buildDepartmentChip(Icons.computer, 'Bilgisayar Bilimleri'),
                const SizedBox(width: 8),
                _buildDepartmentChip(Icons.science, 'Biyoloji'),
                const SizedBox(width: 8),
                _buildDepartmentChip(Icons.attach_money, 'Ekonomi'),
                const SizedBox(width: 8),
                _buildDepartmentChip(Icons.calculate, 'Matematik'),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),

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
                            text: 'Åu anda en yüksek puanlı notlar gösteriliyor: ',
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
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.7,
            ),
            delegate: SliverChildListDelegate([
              const DiscoveryNoteCard(
<<<<<<< Updated upstream
=======
                noteId: 'discovery-1',
>>>>>>> Stashed changes
                title: 'Algoritmalar - 4. Hafta: Sıralama',
                author: 'Alex Chen',
                rating: '4.9',
                reviews: '128',
                tag: 'DİJİTAL',
                color: AppColors.lightPrimary,
              ),
              const DiscoveryNoteCard(
<<<<<<< Updated upstream
=======
                noteId: 'discovery-2',
>>>>>>> Stashed changes
                title: 'Hücre Biyolojisi: Mitoz',
                author: 'Sarah Y.',
                rating: '4.7',
                reviews: '84',
                tag: 'EL YAZISI',
                color: AppColors.darkPrimary,
              ),
              const DiscoveryNoteCard(
                noteId: 'discovery-3',
                title: 'Makroekonomi: Arz',
                author: 'Mike D.',
                rating: '4.8',
                reviews: '210',
                tag: 'DİJİTAL',
                color: AppColors.lightPrimary,
              ),
              const DiscoveryNoteCard(
<<<<<<< Updated upstream
=======
                noteId: 'discovery-4',
>>>>>>> Stashed changes
                title: 'Veri Yapıları: Karma (Hash)',
                author: 'Can Y.',
                rating: '4.9',
                reviews: '45',
                tag: 'DİJİTAL',
                color: AppColors.darkPrimary,
              ),
            ]),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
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









