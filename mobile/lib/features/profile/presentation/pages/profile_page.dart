import 'package:flutter/material.dart';
import 'dart:ui';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/profile_header.dart';
import '../widgets/tabs/overview_tab.dart';
import '../widgets/tabs/activity_tab.dart';
import '../widgets/tabs/saved_tab.dart';
import '../widgets/tabs/liked_tab.dart';
import '../widgets/tabs/repositories_tab.dart';
import '../widgets/tabs/communities_tab.dart';
import 'package:image_picker/image_picker.dart';
import '../../../auth/data/repositories/auth_repository.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AuthRepository _authRepository = AuthRepository();
  final ImagePicker _picker = ImagePicker();
  String? _firstName;
  String? _lastName;
  String? _avatarUrl;
  String? _bio;
  String? _departmentName;
  bool _isLoading = true;
  bool _isUploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _tabController = TabController(length: 6, vsync: this);
  }

  Future<void> _loadProfile() async {
    try {
      final data = await _authRepository.getProfile();
      if (mounted) {
        setState(() {
          _firstName = data['firstName'];
          _lastName = data['lastName'];
          _avatarUrl = data['avatarUrl'];
          _bio = data['bio'];
          _departmentName = data['departmentName'];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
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
        
        final newAvatarUrl = await _authRepository.uploadAvatar(image.path);
        
        if (mounted) {
          setState(() {
            _avatarUrl = newAvatarUrl;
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
    super.dispose();
  }

  Widget _buildTab(String text, int index) {
    final isSelected = _tabController.index == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Tab(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
                  ? AppColors.darkPrimary.withOpacity(0.15)
                  : AppColors.lightPrimary.withOpacity(0.1))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected
                ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                : (isDark ? Colors.white.withOpacity(0.5) : Colors.grey),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.lightPrimary),
        ),
      );
    }

    return Stack(
      children: [
        NestedScrollView(
          physics: const BouncingScrollPhysics(),
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              const SliverToBoxAdapter(
                child: SizedBox(height: 64),
              ), // Global header space
              SliverToBoxAdapter(
                child: ProfileHeader(
                  isDark: isDark,
                  firstName: _firstName,
                  lastName: _lastName,
                  avatarUrl: _avatarUrl,
                  bio: _bio,
                  departmentName: _departmentName,
                  onAvatarTap: _showImageSourceDialog,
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
                      indicatorColor: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                      indicatorWeight: 2,
                      dividerColor: Colors.transparent,
                      tabAlignment: TabAlignment.start,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                      tabs: [
                        _buildTab('Genel Bakış', 0),
                        _buildTab('Kaydedilenler', 1),
                        _buildTab('Beğenilenler', 2),
                        _buildTab('Depolar', 3),
                        _buildTab('Topluluklar', 4),
                        _buildTab('Aktivite', 5),
                      ],
                    ),
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            controller: _tabController,
            children: [
              OverviewTab(isDark: isDark),
              SavedTab(isDark: isDark),
              LikedTab(isDark: isDark),
              RepositoriesTab(isDark: isDark),
              CommunitiesTab(isDark: isDark),
              ActivityTab(isDark: isDark),
            ],
          ),
        ),
        if (_isUploadingAvatar)
          Container(
            color: Colors.black.withOpacity(0.3),
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          ),
      ],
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
