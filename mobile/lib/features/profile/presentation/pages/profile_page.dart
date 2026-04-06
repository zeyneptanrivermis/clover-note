import 'package:flutter/material.dart';
<<<<<<< Updated upstream
import 'dart:ui';
=======
>>>>>>> Stashed changes
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
import '../widgets/profile_header.dart';
import '../widgets/tabs/overview_tab.dart';
import '../widgets/tabs/notes_tab.dart';
import '../widgets/tabs/activity_tab.dart';
import '../widgets/tabs/saved_tab.dart';
import '../widgets/tabs/liked_tab.dart';
import '../widgets/tabs/my_notes_tab.dart';
import '../widgets/tabs/repositories_tab.dart';
import '../widgets/tabs/communities_tab.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/features/profile/data/models/profile_model.dart';
import 'package:mobile/features/profile/data/repositories/profile_repository.dart';
import 'package:mobile/core/network/network.dart';
import '../../../../features/auth/data/models/enum_model.dart';
import '../../../../features/auth/data/repositories/enum_repository.dart';
import '../../../discovery/data/follow_service.dart';
import 'edit_profile_page.dart';
import 'package:mobile/core/services/signalr_service.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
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
  final FollowService _followService = FollowService();
  final ImagePicker _picker = ImagePicker();

  String? _firstName;
  String? _lastName;
  String? _username;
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

  // Kendi profilinde 7 tab, başkasının profilinde 1 tab
  bool _isMe = false;
  int get _tabCount => _isMe || widget.userId == null ? 7 : 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabCount, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    _loadProfile();
<<<<<<< Updated upstream
    // Tab length changes based on whether it is own profile
    _tabController = TabController(
      length: widget.userId == null ? 7 : 1, 
      vsync: this
    );
=======
>>>>>>> Stashed changes

    _followSubscription =
        SignalRService.instance.onFollowStatusChanged.listen((data) {
      final String? incomingUserId = data['userId']?.toString();
<<<<<<< Updated upstream
      
      // Eğer bu profil (kendi profilimiz veya baktığımız kişi) ise güncelle
      if (incomingUserId != null && incomingUserId == _currentProfileUserId) {
=======
      if (incomingUserId != null &&
          incomingUserId == _currentProfileUserId) {
>>>>>>> Stashed changes
        if (mounted) {
          setState(() {
            _followerCount = data['followerCount'] ?? _followerCount;
            _followingCount = data['followingCount'] ?? _followingCount;
<<<<<<< Updated upstream
            // Eğer başkasının profilindeysek takip butonunu da güncelle
=======
>>>>>>> Stashed changes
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
        widget.userId == null
            ? _profileRepository.getInterests()
            : Future.value(<int>[]),
      ]);

      final data = results[0] as ProfileModel;
      final allInterests = results[1] as List<EnumModel>;
      final allDepartments = results[2] as List<EnumModel>;
      final userInterests = results[3] as List<int>;

      final formattedAvatarUrl = ApiEndpoints.getImageUrl(data.avatarUrl);

      if (data.avatarUrl != null) {
        await DioClient.instance.storage.write('user_avatar', formattedAvatarUrl);
        MainWrapper.globalKey.currentState?.refreshAvatar();
      }

      if (mounted) {
        String? deptName = data.departmentName;
        if (data.departman != null) {
          final dept = allDepartments.firstWhere(
            (d) => d.id == data.departman,
            orElse: () => EnumModel(id: -1, name: ''),
          );
          if (dept.id != -1) deptName = dept.name;
        }

        setState(() {
          _firstName = data.name;
          _lastName = data.surname;
          _username = data.username;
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
<<<<<<< Updated upstream
          _isFollowing = _followStatus == 2; // Following = 2
          _currentProfileUserId = data.id; // ID'yi kaydet
          _userName = data.userName;
=======
          _isFollowing = _followStatus == 2;
          _currentProfileUserId = data.id;
>>>>>>> Stashed changes
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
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
<<<<<<< Updated upstream
            _isFollowing = status.status == FollowStatus.following; 
            _followerCount = status.followerCount;
            _followingCount = status.followingCount;
            _followStatus = status.status == FollowStatus.following ? 2 : 1; // Following: 2, Pending: 1
=======
            _isFollowing = true;
            _followerCount++;
>>>>>>> Stashed changes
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
      if (mounted) setState(() => _isFollowLoading = false);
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
        await DioClient.instance.storage
            .write('user_avatar', formattedNewAvatarUrl);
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
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
<<<<<<< Updated upstream
              child: Text(
                'Profil Fotoğrafını Değiştir',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
=======
              child: Text('Profil Fotoğrafını Değiştir',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
>>>>>>> Stashed changes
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
            ListTile(
              leading: const Icon(Icons.face_rounded),
              title: const Text('Varsayılan Seç'),
              onTap: () {
                Navigator.pop(context);
                _showDefaultAvatarsPicker();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showDefaultAvatarsPicker() async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark 
              ? AppColors.darkSurface 
              : AppColors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.lightBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Varsayılan Avatarlar',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<String>>(
                future: _profileRepository.getDefaultAvatars(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Yüklenirken hata oluştu: ${snapshot.error}'));
                  }
                  final avatars = snapshot.data ?? [];
                  if (avatars.isEmpty) {
                    return const Center(child: Text('Hiç varsayılan avatar bulunamadı.'));
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.all(20),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: avatars.length,
                    itemBuilder: (context, index) {
                      final url = avatars[index];
                      return GestureDetector(
                        onTap: () async {
                          Navigator.pop(context);
                          setState(() => _isUploadingAvatar = true);
                          try {
                            final newUrl = await _profileRepository.setDefaultAvatar(url);
                            setState(() {
                              _avatarUrl = newUrl;
                              _isUploadingAvatar = false;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Profil fotoğrafı güncellendi!')),
                            );
                          } catch (e) {
                            setState(() => _isUploadingAvatar = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Hata: $e')),
                            );
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.lightBorder,
                              width: 1,
                            ),
                          ),
                          child: CircleAvatar(
                            backgroundColor: AppColors.lightSurface,
                            backgroundImage: NetworkImage(url),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openFollowersList() {
    _openFollowList(showFollowers: true);
  }

  void _openFollowingList() {
    _openFollowList(showFollowers: false);
  }

  void _openFollowList({required bool showFollowers}) {
    final profileUserId = _currentProfileUserId ?? (widget.userId ?? 'me');
    if (profileUserId == 'me') return; // ID henüz yüklenmediyse bekle
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FollowListPage(
          userId: profileUserId,
          showFollowers: showFollowers,
          isDark: Theme.of(context).brightness == Brightness.dark,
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

<<<<<<< Updated upstream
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
=======
    return Tab(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.brandPrimary.withOpacity(isDark ? 0.2 : 0.1)
              : AppColors.transparent,
          borderRadius: BorderRadius.circular(24),
          border: isSelected 
              ? Border.all(color: AppColors.brandPrimary.withOpacity(0.2), width: 1)
              : null,
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected
                ? AppColors.brandPrimary
                : (isDark ? AppColors.white.withOpacity(0.5) : Colors.grey.shade600),
>>>>>>> Stashed changes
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
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Stack(
        children: [
<<<<<<< Updated upstream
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
=======
          NestedScrollView(
            physics: const BouncingScrollPhysics(),
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                const SliverAppBarSpacer(),
                SliverToBoxAdapter(
                  child: ProfileHeader(
                    isDark: isDark,
                    firstName: _firstName,
                    lastName: _lastName,
                    username: _username,
                    avatarUrl: _avatarUrl,
                    bio: _bio,
                    departmentName: _departmentName,
                    isOwnProfile: isOwnProfile,
                    followerCount: _followerCount,
                    followingCount: _followingCount,
                    followStatus: _followStatus,
                    isFollowLoading: _isFollowLoading,
                    onFollowTap: _handleFollowTap,
                    onAvatarTap: isOwnProfile ? _showImageSourceDialog : null,
                    onFollowersTap: _openFollowersList,
                    onFollowingTap: _openFollowingList,
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverTabDelegate(
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkBackground
                            : AppColors.lightBackground,
                        border: Border(
                          bottom: BorderSide(
                            color: isDark
                                ? AppColors.white.withOpacity(0.05)
                                : AppColors.lightBorder.withOpacity(0.5),
                            width: 1,
                          ),
                        ),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        isScrollable: true,
                        dividerColor: Colors.transparent,
                        overlayColor: WidgetStateProperty.all(Colors.transparent), // Remove splash shadow on click
                        indicator: UnderlineTabIndicator(
                          borderSide: BorderSide(
                            color: AppColors.brandPrimary,
                            width: 2.0,
                          ),
                          insets: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        tabAlignment: TabAlignment.start,
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        labelPadding:
                            const EdgeInsets.symmetric(horizontal: 4),
                        tabs: [
                          _buildTab('Genel Bakış', 0),
                          if (isOwnProfile) ...[
                            _buildTab('Notlarım', 1),
                            _buildTab('Kaydedilenler', 2),
                            _buildTab('Beğenilenler', 3),
                            _buildTab('Depolar', 4),
                            _buildTab('Topluluklar', 5),
                            _buildTab('Aktivite', 6),
                          ],
>>>>>>> Stashed changes
                        ],
                      ),
                    ),
                  ),
                ),
<<<<<<< Updated upstream
              ),
            ];
          },
          body: SafeArea(
            bottom: false,
            child: (!isOwnProfile && _isPrivate && _followStatus != 2)
=======
              ];
            },
            body: (!isOwnProfile && _isPrivate && _followStatus != 2)
>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
                      if (widget.userId == null) ...[
                        MyNotesTab(isDark: isDark),
                        RepositoriesTab(isDark: isDark),
                        SavedTab(isDark: isDark),
                        LikedTab(isDark: isDark),
=======
                      if (isOwnProfile) ...[
                        NotesTab(
                          isDark: isDark,
                          authorName: '${_firstName ?? ""} ${_lastName ?? ""}'.trim(),
                        ),
                        SavedTab(isDark: isDark),
                        LikedTab(isDark: isDark),
                        RepositoriesTab(isDark: isDark),
>>>>>>> Stashed changes
                        CommunitiesTab(isDark: isDark),
                        ActivityTab(isDark: isDark),
                      ],
                    ],
                  ),
          ),
          if (_isUploadingAvatar)
            Container(
              color: AppColors.black.withOpacity(0.3),
              child: const Center(
                child:
                    CircularProgressIndicator(color: AppColors.white),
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
          const Icon(Icons.lock_outline_rounded,
              size: 80, color: AppColors.brandSubtle),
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
              color: AppColors.brandSubtle,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────
// Basit Followers/Following Liste Sayfası
// ──────────────────────────────────────────────────────────
class _FollowListPage extends StatefulWidget {
  final String userId;
  final bool showFollowers;
  final bool isDark;

  const _FollowListPage({
    required this.userId,
    required this.showFollowers,
    required this.isDark,
  });

  @override
  State<_FollowListPage> createState() => _FollowListPageState();
}

class _FollowListPageState extends State<_FollowListPage> {
  final FollowService _followService = FollowService();
  List<dynamic> _list = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final result = widget.showFollowers
          ? await _followService.getFollowers(widget.userId)
          : await _followService.getFollowing(widget.userId);
      if (mounted) setState(() { _list = result; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: widget.isDark
            ? AppColors.darkBackground
            : AppColors.lightBackground,
        elevation: 0,
        title: Text(
          widget.showFollowers ? 'Takipçiler' : 'Takip Edilenler',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: widget.isDark ? AppColors.n0 : AppColors.lightHeading,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new,
              color: widget.isDark ? AppColors.n0 : AppColors.lightHeading),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.brandPrimary))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  itemCount: _list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final item = _list[i];
                    if (item is! Map<String, dynamic>) return const SizedBox();
                    
                    final String userId = (item['userId'] ?? item['id'] ?? '').toString();
                    final name = item['fullName'] ?? item['name'] ?? item['username'] ?? '';
                    final username = item['username'] ?? '';
                    final avatar = item['avatarUrl'] ?? item['avatar'] ?? '';
                    final bool following = item['isFollowing'] ?? false;

                    return Container(
                      decoration: BoxDecoration(
                        color: widget.isDark ? AppColors.darkSurface : AppColors.n0,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.black.withOpacity(widget.isDark ? 0.2 : 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                        border: Border.all(
                          color: widget.isDark 
                              ? AppColors.darkBorder.withOpacity(0.5) 
                              : AppColors.lightBorder.withOpacity(0.5),
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.brandPrimary.withOpacity(0.2),
                              width: 2,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 24,
                            backgroundColor: AppColors.lightSurface,
                            backgroundImage: avatar.isNotEmpty
                                ? NetworkImage(ApiEndpoints.getImageUrl(avatar))
                                : null,
                            child: avatar.isEmpty
                                ? const Icon(Icons.person, color: AppColors.lightSubtle)
                                : null,
                          ),
                        ),
                        title: Text(
                          name.toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: widget.isDark ? AppColors.n0 : AppColors.lightHeading,
                          ),
                        ),
                        subtitle: username.isNotEmpty
                            ? Text(
                                '@$username',
                                style: const TextStyle(
                                  color: AppColors.brandPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              )
                            : null,
                        trailing: !widget.showFollowers 
                          ? _UnfollowButton(
                              isDark: widget.isDark,
                              onPressed: () async {
                                try {
                                  await _followService.unfollowUser(userId);
                                  setState(() {
                                    _list.removeAt(i);
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('$name takipten çıkarıldı.'),
                                      backgroundColor: AppColors.brandPrimary,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                  );
                                } catch (e) {
                                  // Hata durumunda kullanıcıyı bilgilendir
                                }
                              },
                            )
                          : null,
                      ),
                    );
                  },
                ),
    );
  }
}

class _UnfollowButton extends StatelessWidget {
  final bool isDark;
  final VoidCallback onPressed;

  const _UnfollowButton({required this.isDark, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        'Takibi Bırak',
        style: TextStyle(
          color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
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
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(_SliverTabDelegate oldDelegate) => true;
}
