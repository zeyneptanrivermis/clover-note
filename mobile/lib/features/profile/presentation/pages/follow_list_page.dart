import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/widgets/clover_alert.dart';
import '../../../discovery/data/follow_service.dart';
import '../../../../core/models/user_search_result.dart';
import '../../../../core/models/follow_status_model.dart';
import '../../../../core/enums/follow_status.dart';
import '../../../discovery/presentation/widgets/user_search_card.dart';
import 'profile_page.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';

class FollowListPage extends StatefulWidget {
  final String userId;
  final bool isFollowers;
  final bool isOwnProfile;
  final VoidCallback? onRefresh;

  const FollowListPage({
    super.key,
    required this.userId,
    required this.isFollowers,
    this.isOwnProfile = false,
    this.onRefresh,
  });

  String get title => isFollowers ? 'Takipçiler' : 'Takip Edilenler';

  @override
  State<FollowListPage> createState() => _FollowListPageState();
}

class _FollowListPageState extends State<FollowListPage> {
  final FollowService _followService = FollowService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<UserSearchResult> _users = [];
  bool _isLoading = true;
  String? _error;
  bool _changed = false; // Bir değişiklik yapıldı mı?
  FollowStatusModel? _lastStatus; // En son dönen sayı verisi

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final List<UserSearchResult> users;
      if (widget.isFollowers) {
        users = await _followService.getFollowers(widget.userId);
      } else {
        users = await _followService.getFollowing(widget.userId);
      }

      if (mounted) {
        setState(() {
          _users = users;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Yükleme başarısız oldu: $e';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleFollowTap(UserSearchResult user, int index) async {
    try {
      FollowStatusModel? status;
      if (user.followStatus == FollowStatus.none) {
        status = await _followService.followUser(user.id);
      } else {
        status = await _followService.unfollowUser(user.id);
      }
      
      if (mounted && status != null) {
        setState(() {
          _changed = true;
          _lastStatus = status;
        });
        widget.onRefresh?.call(); // Profil sayfasını anında tetikle
        _fetchUsers();
      }
    } catch (e) {
      if (mounted) {
        CloverAlert.show(
          context,
          title: 'Hata',
          message: 'İşlem başarısız oldu.',
          type: CloverAlertType.error,
        );
      }
    }
  }

  Future<void> _handleRemoveFollower(UserSearchResult user) async {
    try {
      final status = await _followService.removeFollower(user.id);
      if (mounted && status != null) {
        setState(() {
          _changed = true;
          _lastStatus = status;
        });
        CloverAlert.show(
          context,
          title: 'Başarılı',
          message: 'Takipçi çıkarıldı.',
          type: CloverAlertType.success,
        );
        widget.onRefresh?.call(); // Profil sayfasını anında tetikle
        _fetchUsers();
      }
    } catch (e) {
      if (mounted) {
        CloverAlert.show(
          context,
          title: 'Hata',
          message: 'İşlem başarısız oldu.',
          type: CloverAlertType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredUsers = _users.where((u) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return u.userName.toLowerCase().contains(q) ||
          u.fullName.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        // Instagram-style Search Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 80, 20, 10),
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF262626) : const Color(0xFFEFEFEF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              style: TextStyle(
                fontSize: 14,
                color: isDark ? AppColors.white : AppColors.lightHeading,
              ),
              decoration: InputDecoration(
                hintText: 'Ara...',
                hintStyle: TextStyle(
                  fontSize: 14,
                  color: isDark
                      ? Colors.white.withOpacity(0.4)
                      : AppColors.lightSubtle,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: isDark
                      ? Colors.white.withOpacity(0.4)
                      : AppColors.lightSubtle,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        child: Icon(
                          Icons.cancel_rounded,
                          size: 16,
                          color: isDark
                              ? Colors.white.withOpacity(0.4)
                              : AppColors.lightSubtle,
                        ),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ),

        // List
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_error!,
                              style:
                                  const TextStyle(color: AppColors.lightSubtle)),
                          TextButton(
                            onPressed: _fetchUsers,
                            child: const Text('Tekrar Dene'),
                          ),
                        ],
                      ),
                    )
                  : filteredUsers.isEmpty
                      ? Center(
                          child: Text(
                            _searchQuery.isNotEmpty
                                ? 'Sonuç bulunamadı.'
                                : 'Henüz hiç kimse yok.',
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.white.withOpacity(0.5)
                                  : AppColors.lightSubtle,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                          itemCount: filteredUsers.length,
                          itemBuilder: (context, index) {
                            final user = filteredUsers[index];
                            return UserSearchCard(
                              user: user,
                              onFollowTap: () => _handleFollowTap(user, index),
                              onRemoveTap: (widget.isFollowers &&
                                      widget.isOwnProfile)
                                  ? () => _handleRemoveFollower(user)
                                  : null,
                              onCardTap: () {
                                MainWrapper.globalKey.currentState?.pushPage(
                                  ProfilePage(userId: user.id),
                                );
                              },
                            );
                          },
                        ),
        ),
      ],
    );
  }
}
