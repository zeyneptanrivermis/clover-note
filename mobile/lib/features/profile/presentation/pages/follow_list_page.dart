import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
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
  final VoidCallback? onRefresh; // Yeni eklendi

  const FollowListPage({
    super.key,
    required this.userId,
    required this.isFollowers,
    this.isOwnProfile = false,
    this.onRefresh,
  });

  @override
  State<FollowListPage> createState() => _FollowListPageState();
}

class _FollowListPageState extends State<FollowListPage> {
  final FollowService _followService = FollowService();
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('İşlem başarısız: $e')),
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Takipçi çıkarıldı.')),
        );
        widget.onRefresh?.call(); // Profil sayfasını anında tetikle
        _fetchUsers();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('İşlem başarısız: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = widget.isFollowers ? 'Takipçiler' : 'Takip Edilenler';

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Stack(
        children: [
          Column(
            children: [
              SliverPageLayout.box(context),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(_error!, style: const TextStyle(color: AppColors.lightSubtle)),
                                TextButton(
                                  onPressed: _fetchUsers,
                                  child: const Text('Tekrar Dene'),
                                ),
                              ],
                            ),
                          )
                        : _users.isEmpty
                            ? Center(
                                child: Text(
                                  'Henüz hiç kimse yok.',
                                  style: TextStyle(
                                    color: isDark ? AppColors.white.withOpacity(0.5) : AppColors.lightSubtle,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                itemCount: _users.length,
                                itemBuilder: (context, index) {
                                  final user = _users[index];
                                  return UserSearchCard(
                                    user: user,
                                    onFollowTap: () => _handleFollowTap(user, index),
                                    onRemoveTap: (widget.isFollowers && widget.isOwnProfile)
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
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CustomAppBar(
              title: title,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                onPressed: () => Navigator.pop(context, _changed ? _lastStatus : null),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
