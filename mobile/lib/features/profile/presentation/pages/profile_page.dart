import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
import 'package:mobile/features/messaging/presentation/providers/messaging_provider.dart';
import 'package:mobile/features/messaging/presentation/pages/chat_page.dart';
import '../widgets/profile_header.dart';
import '../widgets/tabs/overview_tab.dart';
import '../widgets/tabs/notes_tab.dart';
import '../widgets/tabs/activity_tab.dart';
import '../widgets/tabs/saved_tab.dart';
import '../widgets/tabs/liked_tab.dart';
import '../widgets/tabs/my_notes_tab.dart';
import '../widgets/tabs/repositories_tab.dart';
import '../widgets/tabs/communities_tab.dart';
import '../widgets/tabs/posts_tab.dart';
import 'package:mobile/features/notes/data/repositories/note_repository_impl.dart';
import 'package:mobile/features/posts/presentation/providers/post_provider.dart';
import 'package:mobile/features/posts/domain/models/create_post_request.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/features/profile/data/models/profile_model.dart';
import 'package:mobile/features/profile/data/models/streak_model.dart';
import 'package:mobile/features/profile/data/repositories/profile_repository.dart';
import 'package:mobile/core/network/network.dart';
import '../../../../features/auth/data/models/enum_model.dart';
import '../../../../features/auth/data/repositories/enum_repository.dart';
import '../../../discovery/data/follow_service.dart';
import 'edit_profile_page.dart';
import 'package:mobile/core/services/signalr_service.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'dart:async';
import 'package:mobile/shared/ui/widgets/clover_alert.dart';

import 'package:mobile/core/enums/follow_status.dart';
import 'follow_list_page.dart';
import 'package:mobile/core/models/user_search_result.dart';

class ProfilePage extends ConsumerStatefulWidget {
  final String? userId;
  const ProfilePage({super.key, this.userId});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _tabControllerInitialized = false;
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
  int _postCount = 0;
  int _noteCount = 0;
  bool _isFollowing = false;
  bool _isFollowLoading = false;
  bool _isStartingDm = false;
  bool _isPrivate = false;
  int _followStatus = 0;
  StreakModel? _streakData;
  StreamSubscription? _followSubscription;
  String? _currentProfileUserId;
  String? _userName;

  // Kendi profilinde 6 tab (veya ayara göre 7), başkasının profilinde 4 tab
  bool _isMe = false;
  bool _showActivityTimeline = true;
  int get _tabCount => (_isMe || widget.userId == null) ? (6 + (_showActivityTimeline ? 1 : 0)) : 4;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabCount, vsync: this);
    _tabControllerInitialized = true;
    _loadProfile();

    _followSubscription =
        SignalRService.instance.onFollowStatusChanged.listen((data) {
      final String? incomingUserId = data['userId']?.toString();
      if (incomingUserId != null &&
          incomingUserId == _currentProfileUserId) {
        if (mounted) {
          setState(() {
            _followerCount = data['followerCount'] ?? _followerCount;
            _followingCount = data['followingCount'] ?? _followingCount;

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
        _profileRepository.getActivityTimelineVisibility(),
        _profileRepository.getStreak(userId: widget.userId),
      ]);

      final data = results[0] as ProfileModel;
      final allInterests = results[1] as List<EnumModel>? ?? [];
      final allDepartments = results[2] as List<EnumModel>? ?? [];
      final userInterests = results[3] as List<int>? ?? [];
      final showTimeline = results[4] as bool? ?? true;
      final streakData = results[5] as StreakModel?;

      final formattedAvatarUrl = ApiEndpoints.getImageUrl(data.avatarUrl);

      if (data.avatarUrl != null && widget.userId == null) {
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
          _isFollowing = _followStatus == 2;
          _currentProfileUserId = data.id;
          _username = data.username;
          _showActivityTimeline = showTimeline;
          _streakData = streakData;
        });

        // Ekstra: Post ve Not sayılarını çek
        try {
          final postsUseCase = ref.read(getUserPostsUseCaseProvider);
          final noteRepository = NoteRepositoryImpl();
          
          final profileId = data.id ?? widget.userId;
          if (profileId != null) {
            final postResults = await postsUseCase(GetPagedPostsParams(id: profileId));
            final noteResults = widget.userId != null 
                ? await noteRepository.getUserNotes(profileId)
                : await noteRepository.getMyNotes();

            if (mounted) {
              setState(() {
                postResults.fold((_) => _postCount = 0, (list) => _postCount = list.length);
                _noteCount = noteResults.length;
              });
            }
          }
        } catch (e) {
          debugPrint('Sayılar yüklenirken hata: $e');
        }

        // TabController'ı yeni uzunluğa göre yeniden oluştur
        if (_tabControllerInitialized) {
          _tabController.dispose();
        }
        _tabController = TabController(length: _tabCount, vsync: this);
        _tabControllerInitialized = true;

        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      debugPrint('Profil yükleme hatası: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        CloverAlert.show(
          context,
          title: 'Hata',
          message: 'Profil yüklenemedi.',
          type: CloverAlertType.error,
        );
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
            _followStatus = status.status == FollowStatus.following ? 2 : 1; 
            if (_isFollowing) _followerCount++; // Fallback if status doesn't have it
          });
        }
      }
    } catch (e) {
      if (mounted) {
        CloverAlert.show(
          context,
          title: 'Hata',
          message: 'İşlem sırasında bir hata oluştu.',
          type: CloverAlertType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isFollowLoading = false);
    }
  }

  Future<void> _handleMessageTap() async {
    if (widget.userId == null || _isStartingDm) return;
    setState(() => _isStartingDm = true);
    try {
      final conv = await ref.read(messagingProvider.notifier).openDirect(widget.userId!);
      if (!mounted) return;
      if (conv == null) {
        if (mounted) {
          CloverAlert.show(
            context,
            title: 'Bilgi',
            message: 'Konuşma başlatılamadı.',
            type: CloverAlertType.warning,
          );
        }
        return;
      }
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatPage(
            conversationId: conv!.id,
            displayName: '${_firstName ?? ""} ${_lastName ?? ""}'.trim(),
            displayAvatarUrl: _avatarUrl,
            isGroup: false,
          ),
        ),
      );
    } catch (e) {
      debugPrint('openDirect error: $e');
      if (mounted) {
        CloverAlert.show(
          context,
          title: 'Hata',
          message: 'Konuşma başlatılamadı.',
          type: CloverAlertType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isStartingDm = false);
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
          CloverAlert.show(
            context,
            title: 'Başarılı',
            message: 'Profil fotoğrafı güncellendi!',
            type: CloverAlertType.success,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploadingAvatar = false);
        CloverAlert.show(
          context,
          title: 'Hata',
          message: 'Yükleme sırasında bir hata oluştu.',
          type: CloverAlertType.error,
        );
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark 
                ? AppColors.darkSurface.withOpacity(0.9) 
                : AppColors.white.withOpacity(0.9),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.white.withOpacity(0.1)
                  : AppColors.black.withOpacity(0.05),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.n400.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Profil Fotoğrafını Değiştir',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 32),
              _buildMenuOption(
                icon: Icons.photo_library_rounded,
                title: 'Galeriden Seç',
                subtitle: 'Galerinizdeki fotoğraflardan birini kullanın',
                color: Colors.blue,
                onTap: () {
                  Navigator.pop(context);
                  _pickAndUploadAvatar(ImageSource.gallery);
                },
              ),
              const SizedBox(height: 16),
              _buildMenuOption(
                icon: Icons.camera_alt_rounded,
                title: 'Kamera ile Çek',
                subtitle: 'Hemen bir fotoğraf çekin',
                color: Colors.orange,
                onTap: () {
                  Navigator.pop(context);
                  _pickAndUploadAvatar(ImageSource.camera);
                },
              ),
              const SizedBox(height: 16),
              _buildMenuOption(
                icon: Icons.face_rounded,
                title: 'Varsayılan Seç',
                subtitle: 'Eğlenceli avatarlarımızdan birini deneyin',
                color: Colors.purple,
                onTap: () {
                  Navigator.pop(context);
                  _showDefaultAvatarsPicker();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? AppColors.white.withOpacity(0.05) : AppColors.black.withOpacity(0.05),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? AppColors.n400 : AppColors.n600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDark ? AppColors.n700 : AppColors.n300,
            ),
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
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark 
                ? AppColors.darkSurface.withOpacity(0.9) 
                : AppColors.white.withOpacity(0.9),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.white.withOpacity(0.1)
                  : AppColors.black.withOpacity(0.05),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.n400.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                child: Text(
                  'Varsayılan Avatarlar',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              Expanded(
                child: FutureBuilder<List<String>>(
                  future: _profileRepository.getDefaultAvatars(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: AppColors.brandPrimary));
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Yüklenirken hata oluştu: ${snapshot.error}'));
                    }
                    final avatars = snapshot.data ?? [];
                    if (avatars.isEmpty) {
                      return const Center(child: Text('Hiç varsayılan avatar bulunamadı.'));
                    }
                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                        childAspectRatio: 1,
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
                              CloverAlert.show(
                                context,
                                title: 'Başarılı',
                                message: 'Profil fotoğrafı güncellendi!',
                                type: CloverAlertType.success,
                              );
                            } catch (e) {
                              setState(() => _isUploadingAvatar = false);
                              CloverAlert.show(
                                context,
                                title: 'Hata',
                                message: 'Bir hata oluştu.',
                                type: CloverAlertType.error,
                              );
                            }
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.brandPrimary.withOpacity(0.2),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.network(
                                url,
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                                },
                              ),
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
    if (profileUserId == 'me') return;
    
    final isOwnProfile = widget.userId == null;
    final refreshCallback = () => _loadProfile();
    final title = showFollowers ? 'Takipçiler' : 'Takip Edilenler';
    
    MainWrapper.globalKey.currentState?.pushPage(
      FollowListPage(
        userId: profileUserId,
        isFollowers: showFollowers,
        isOwnProfile: isOwnProfile,
        onRefresh: refreshCallback,
      ),
      title: title,
    );
  }

  @override
  void dispose() {
    if (_tabControllerInitialized) {
      _tabController.dispose();
    }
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
                    : (isDark ? AppColors.white.withOpacity(0.6) : AppColors.n500),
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
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Stack(
        children: [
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
                    postCount: _postCount,
                    noteCount: _noteCount,
                    followStatus: _followStatus,
                    isFollowLoading: _isFollowLoading,
                    onFollowTap: _handleFollowTap,
                    onAvatarTap: isOwnProfile ? _showImageSourceDialog : null,
                    onFollowersTap: _openFollowersList,
                    onFollowingTap: _openFollowingList,
                    onMessageTap: isOwnProfile ? null : _handleMessageTap,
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
                        indicatorSize: TabBarIndicatorSize.label,
                        indicator: UnderlineTabIndicator(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(4),
                          ),
                          borderSide: const BorderSide(
                            color: AppColors.brandPrimary,
                            width: 3.0,
                          ),
                          insets: EdgeInsets.zero,
                        ),
                        tabAlignment: TabAlignment.start,
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        labelPadding:
                            const EdgeInsets.symmetric(horizontal: 4),
                        tabs: [
                          _buildTab('Genel Bakış', 0),
                          if (isOwnProfile) ...[
                            _buildTab('Paylaşımlarım', 1),
                            _buildTab('Notlarım', 2),
                            _buildTab('Depolarım', 3),
                            _buildTab('Beğenilerim', 4),
                            _buildTab('Kaydedilenlerim', 5),
                            if (_showActivityTimeline) _buildTab('Aktivitem', 6),
                          ] else ...[
                            _buildTab('Paylaşımlar', 1),
                            _buildTab('Notlar', 2),
                            _buildTab('Depolar', 3),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ];
            },
            body: (!isOwnProfile && _isPrivate && _followStatus != 2)
                ? _buildLockedProfileView(isDark)
                : TabBarView(
                    controller: _tabController,
                    children: [
                      OverviewTab(
                        isDark: isDark,
                        interests: _interests,
                        interestNames: _interestNames,
                        allInterests: _allInterests,
                        showStreak: _showActivityTimeline,
                        streakData: _streakData,
                      ),
                      if (isOwnProfile) ...[
                        PostsTab(
                          isDark: isDark,
                          userId: _currentProfileUserId ?? '',
                        ),
                        NotesTab(
                          isDark: isDark,
                          authorName: '${_firstName ?? ""} ${_lastName ?? ""}'.trim(),
                        ),
                        RepositoriesTab(isDark: isDark),
                        LikedTab(isDark: isDark),
                        SavedTab(isDark: isDark),
                        if (_showActivityTimeline) ActivityTab(isDark: isDark),
                      ] else ...[
                        PostsTab(
                          isDark: isDark,
                          userId: widget.userId ?? '',
                        ),
                        NotesTab(
                          isDark: isDark,
                          authorName: '${_firstName ?? ""} ${_lastName ?? ""}'.trim(),
                          userId: widget.userId,
                        ),
                        RepositoriesTab(
                          isDark: isDark,
                          userId: widget.userId,
                        ),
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
                    if (item is! UserSearchResult) return const SizedBox();
                    
                    final userId = item.id;
                    final name = item.fullName;
                    final username = item.userName;
                    final avatar = item.avatarUrl ?? '';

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
                                  CloverAlert.show(
                                    context,
                                    title: 'Başarılı',
                                    message: '$name takipten çıkarıldı.',
                                    type: CloverAlertType.success,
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
