import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
import '../widgets/profile_header.dart';
import '../widgets/tabs/overview_tab.dart';
import '../widgets/tabs/activity_tab.dart';
import '../widgets/tabs/saved_tab.dart';
import '../widgets/tabs/liked_tab.dart';
import '../widgets/tabs/my_notes_tab.dart';
import '../widgets/tabs/repositories_tab.dart';
import '../widgets/tabs/communities_tab.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/features/profile/data/models/profile_model.dart';
import 'package:mobile/features/profile/data/repositories/profile_repository.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/core/network/interceptors/error_interceptor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/network/network.dart';
import 'package:mobile/core/services/services.dart';
import '../../../../features/auth/data/models/enum_model.dart';
import '../../../../features/auth/data/repositories/enum_repository.dart';
import '../../../discovery/data/follow_service.dart';
import 'edit_profile_page.dart';
import 'package:mobile/core/services/signalr_service.dart';
import 'dart:async';

import 'package:mobile/core/enums/follow_status.dart';
import 'follow_list_page.dart';

class ProfilePage extends StatefulWidget {
  final String? userId;
  const ProfilePage({super.key, this.userId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ProfileRepository _profileRepository = ProfileRepository();
  final EnumRepository _enumRepository = EnumRepository();
  final FollowService _followService = FollowService(); // Yeni eklendi
  final ImagePicker _picker = ImagePicker();
  String? _firstName;
  String? _lastName;
  String? _avatarUrl;
  String? _bio;
  String? _departmentName;
  List<int> _interests = [];
  List<String> _interestNames = [];
  List<EnumModel> _allInterests = [];
  bool _isLoading = true;
  bool _isUploadingAvatar = false;
  int _followerCount = 0;
  int _followingCount = 0;
  bool _isFollowing = false;
  bool _isFollowLoading = false;
  bool _isPrivate = false;
  int _followStatus = 0;
  StreamSubscription? _followSubscription;
  String? _currentProfileUserId;
  String? _userName;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    // Tab length changes based on whether it is own profile
    _tabController = TabController(
      length: widget.userId == null ? 7 : 1, 
      vsync: this
    );

    // SignalR Takip Durumu Dinleyicisi
    _followSubscription = SignalRService.instance.onFollowStatusChanged.listen((data) {
      final String? incomingUserId = data['userId']?.toString();
      
      // Eğer bu profil (kendi profilimiz veya baktığımız kişi) ise güncelle
      if (incomingUserId != null && incomingUserId == _currentProfileUserId) {
        if (mounted) {
          setState(() {
            _followerCount = data['followerCount'] ?? _followerCount;
            _followingCount = data['followingCount'] ?? _followingCount;
            // Eğer başkasının profilindeysek takip butonunu da güncelle
            if (widget.userId != null) {
              _isFollowing = data['isFollowing'] ?? _isFollowing;
            }
          });
        }
      }
    });
  }

  Future<void> _loadProfile() async {
    try {
      final results = await Future.wait<dynamic>([
        _profileRepository.getProfile(userId: widget.userId),
        _enumRepository.getInterests(),
        _enumRepository.getDepartments(),
        widget.userId == null ? _profileRepository.getInterests() : Future.value(<int>[]),
      ]);
      
      final data = results[0] as ProfileModel;
      final allInterests = results[1] as List<EnumModel>;
      final allDepartments = results[2] as List<EnumModel>;
      final userInterests = results[3] as List<int>;

      final formattedAvatarUrl = ApiEndpoints.getImageUrl(data.avatarUrl);

      if (data.avatarUrl != null) {
        await DioClient.instance.storage.write('user_avatar', formattedAvatarUrl);
        // Refresh the global app bar avatar
        MainWrapper.globalKey.currentState?.refreshAvatar();
      }

      if (mounted) {
        // Find department name if missing or via ID
        String? deptName = data.departmentName;
        if (data.departman != null) {
          final dept = allDepartments.firstWhere(
            (d) => d.id == data.departman,
            orElse: () => EnumModel(id: -1, name: ''),
          );
          if (dept.id != -1) {
            deptName = dept.name;
          }
        }

        setState(() {
          _firstName = data.name;
          _lastName = data.surname;
          _avatarUrl = formattedAvatarUrl;
          _bio = data.bio;
          _departmentName = deptName;
          _interests = {
            ...userInterests,
            ...(data.interests ?? []),
          }.toList();
          _interestNames = data.interestNames ?? [];
          _allInterests = allInterests;
          _followerCount = data.followerCount ?? 0;
          _followingCount = data.followingCount ?? 0;
          _followStatus = data.followStatus ?? 0;
          _isPrivate = data.isPrivate;
          _isFollowing = _followStatus == 2; // Following = 2
          _currentProfileUserId = data.id; // ID'yi kaydet
          _userName = data.userName;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleFollowTap() async {
    if (widget.userId == null) return;
    
    setState(() => _isFollowLoading = true);
    
    try {
      if (_isFollowing) {
        final status = await _followService.unfollowUser(widget.userId!);
        if (mounted && status != null) {
          setState(() {
            _isFollowing = false;
            _followerCount = status.followerCount;
            _followingCount = status.followingCount;
            _followStatus = 0; // None
          });
        }
      } else {
        final status = await _followService.followUser(widget.userId!);
        if (mounted && status != null) {
          setState(() {
            _isFollowing = status.status == FollowStatus.following; 
            _followerCount = status.followerCount;
            _followingCount = status.followingCount;
            _followStatus = status.status == FollowStatus.following ? 2 : 1; // Following: 2, Pending: 1
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('İşlem sırasında bir hata oluştu.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isFollowLoading = false);
      }
    }
  }


  Future<void> _pickAndUploadAvatar(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1000,
        maxHeight: 1000,
        imageQuality: 85,
      );
      
      if (image != null && mounted) {
        setState(() => _isUploadingAvatar = true);
        
        final newAvatarUrl = await _profileRepository.uploadAvatar(image);
        final formattedNewAvatarUrl = ApiEndpoints.getImageUrl(newAvatarUrl);
        await DioClient.instance.storage.write('user_avatar', formattedNewAvatarUrl);
        
        if (mounted) {
          setState(() {
            _avatarUrl = formattedNewAvatarUrl;
            _isUploadingAvatar = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profil fotoğrafı güncellendi!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploadingAvatar = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Yükleme sırasında bir hata oluştu.')),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Profil Fotoğrafını Değiştir',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Galeriden Seç'),
              onTap: () {
                Navigator.pop(context);
                _pickAndUploadAvatar(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: const Text('Kamera ile Çek'),
              onTap: () {
                Navigator.pop(context);
                _pickAndUploadAvatar(ImageSource.camera);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _followSubscription?.cancel();
    super.dispose();
  }

  Widget _buildTab(String text, int index) {
    return AnimatedBuilder(
      animation: _tabController,
      builder: (context, _) {
        final isSelected = _tabController.index == index;
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Tab(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? (isDark
                      ? AppColors.brandPrimary.withOpacity(0.15)
                      : AppColors.brandPrimary.withOpacity(0.1))
                  : AppColors.transparent,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              text,
              style: TextStyle(
                color: isSelected
                    ? (isDark ? AppColors.brandPrimary : AppColors.brandPrimary)
                    : (isDark ? AppColors.white.withOpacity(0.5) : Colors.grey),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isOwnProfile = widget.userId == null;

    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.brandPrimary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Stack(
        children: [
        NestedScrollView(
          physics: const BouncingScrollPhysics(),
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverPageLayout(),
              SliverToBoxAdapter(
                child: ProfileHeader(
                  isDark: isDark,
                  firstName: _firstName,
                  lastName: _lastName,
                  avatarUrl: _avatarUrl,
                  bio: _bio,
                  departmentName: _departmentName,
                  isOwnProfile: widget.userId == null,
                  followerCount: _followerCount,
                  followingCount: _followingCount,
                  followStatus: _followStatus,
                  isFollowLoading: _isFollowLoading,
                  onFollowTap: _handleFollowTap,
                  onFollowersTap: () {
                    if (_currentProfileUserId != null) {
                      MainWrapper.globalKey.currentState?.pushPage(
                        FollowListPage(
                          userId: _currentProfileUserId!,
                          isFollowers: true,
                          isOwnProfile: widget.userId == null,
                          onRefresh: _loadProfile, // Yeni eklendi
                        ),
                      );
                    }
                  },
                  onFollowingTap: () {
                    if (_currentProfileUserId != null) {
                      MainWrapper.globalKey.currentState?.pushPage(
                        FollowListPage(
                          userId: _currentProfileUserId!,
                          isFollowers: false,
                          isOwnProfile: widget.userId == null,
                          onRefresh: _loadProfile, // Yeni eklendi
                        ),
                      );
                    }
                  },
                  onAvatarTap: widget.userId == null ? _showImageSourceDialog : null,
                  onSettingsTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EditProfilePage(),
                      ),
                    );
                    if (result == true) {
                      _loadProfile();
                    }
                  },
                  userName: _userName,
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverTabDelegate(
                  child: Container(
                    color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                      child: TabBar(
                        controller: _tabController,
                        isScrollable: true,
                        overlayColor: WidgetStateProperty.all(AppColors.transparent),
                        splashFactory: NoSplash.splashFactory,
                        indicatorColor: isDark ? AppColors.brandPrimary : AppColors.brandPrimary,
                        indicatorWeight: 2,
                        dividerColor: AppColors.transparent,
                      tabAlignment: TabAlignment.start,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                      tabs: [
                        _buildTab('Genel Bakış', 0),
                        if (widget.userId == null) ...[
                          _buildTab('Notlarım', 1),
                          _buildTab('Depolarım', 2),
                          _buildTab('Kaydedilenler', 3),
                          _buildTab('Beğenilenler', 4),
                          _buildTab('Topluluklar', 5),
                          _buildTab('Aktivite', 6),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ];
          },
          body: SafeArea(
            bottom: false,
            child: (!isOwnProfile && _isPrivate && _followStatus != 2)
                ? _buildLockedProfileView(isDark)
                : TabBarView(
                    controller: _tabController,
                    children: [
                      OverviewTab(
                        isDark: isDark,
                        interests: _interests,
                        interestNames: _interestNames,
                        allInterests: _allInterests,
                      ),
                      if (widget.userId == null) ...[
                        MyNotesTab(isDark: isDark),
                        RepositoriesTab(isDark: isDark),
                        SavedTab(isDark: isDark),
                        LikedTab(isDark: isDark),
                        CommunitiesTab(isDark: isDark),
                        ActivityTab(isDark: isDark),
                      ],
                    ],
                  ),
          ),
        ),
        if (_isUploadingAvatar)
          Container(
            color: AppColors.black.withOpacity(0.3),
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLockedProfileView(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 64),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          const Icon(
            Icons.lock_outline_rounded,
            size: 80,
            color: AppColors.brandSubtle,
          ),
          const SizedBox(height: 24),
          Text(
            'Bu hesap gizlidir',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: isDark ? AppColors.white : AppColors.brandHeading,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Paylaşımları, beğenileri ve detayları görmek için takip isteği gönder.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppColors.brandSubtle : AppColors.brandSubtle,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SliverTabDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _SliverTabDelegate({required this.child});

  @override
  double get minExtent => 48;
  @override
  double get maxExtent => 48;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(_SliverTabDelegate oldDelegate) {
    return true;
  }
}









