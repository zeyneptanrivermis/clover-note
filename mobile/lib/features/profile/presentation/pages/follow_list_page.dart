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

    return _isLoading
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
                    padding: const EdgeInsets.fromLTRB(24, 80, 24, 100),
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
                  );
  }
}
