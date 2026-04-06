import 'package:flutter/material.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../../auth/data/models/enum_model.dart';
import '../../../auth/data/repositories/enum_repository.dart';
import 'package:mobile/core/network/network.dart';
import '../../data/models/profile_model.dart';
import '../../data/repositories/profile_repository.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import '../widgets/edit_profile/avatar_picker_field.dart';
import '../widgets/edit_profile/interests_editor.dart';
import '../widgets/edit_profile/profile_text_fields.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final ProfileRepository _profileRepository = ProfileRepository();
  final EnumRepository _enumRepository = EnumRepository();
  final ImagePicker _picker = ImagePicker();

  late TextEditingController _nameController;
  late TextEditingController _bioController;

  bool _isLoading = true;
  bool _isSaving = false;
  ProfileModel? _profile;

  List<EnumModel> _universities = [];
  List<EnumModel> _departments = [];
  List<EnumModel> _allInterests = [];

  int? _selectedUniversityId;
  int? _selectedDepartmentId;
  final List<int> _selectedInterests = [];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _bioController = TextEditingController();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final results = await Future.wait<dynamic>([
        _profileRepository.getProfile(),
        _enumRepository.getUniversities(),
        _enumRepository.getDepartments(),
        _enumRepository.getInterests(),
        _profileRepository.getInterests(),
      ]);

      setState(() {
        _profile = results[0] as ProfileModel;
        _universities = results[1] as List<EnumModel>;
        _departments = results[2] as List<EnumModel>;
        _allInterests = results[3] as List<EnumModel>;
        final userInterests = results[4] as List<int>;

        final fullName = [_profile?.name, _profile?.surname]
            .where((e) => e != null && e.isNotEmpty)
            .join(' ');

        _nameController.text = fullName;
        _bioController.text = _profile?.bio ?? "";
        _selectedUniversityId = _profile?.universite;
        _selectedDepartmentId = _profile?.departman;
        _selectedInterests.clear();
        _selectedInterests.addAll(userInterests);

        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    setState(() => _isSaving = true);
    try {
      final names = _nameController.text.trim().split(' ');
      final firstName = names.isNotEmpty ? names[0] : "";
      final lastName = names.length > 1 ? names.sublist(1).join(' ') : "";

      await _profileRepository.updateProfile(
        ProfileModel(
          name: firstName,
          surname: lastName,
          bio: _bioController.text.trim(),
          universite: _selectedUniversityId,
          departman: _selectedDepartmentId,
          interests: _selectedInterests,
        ),
      );

      if (_selectedInterests.isNotEmpty) {
        await _profileRepository.updateInterests(_selectedInterests);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil başarıyla güncellendi.')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _pickAvatar() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _isSaving = true);
      try {
        final newUrl = await _profileRepository.uploadAvatar(image);
        final formattedUrl = ApiEndpoints.getImageUrl(newUrl);
        await DioClient.instance.storage.write('user_avatar', formattedUrl);
        MainWrapper.globalKey.currentState?.refreshAvatar();
        setState(() {
          _profile = ProfileModel(
            name: _profile?.name,
            surname: _profile?.surname,
            bio: _profile?.bio,
            universite: _profile?.universite,
            departman: _profile?.departman,
            avatarUrl: formattedUrl,
          );
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Avatar yüklenemedi.')),
          );
        }
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: _buildAppBar(context, isDark),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _buildMainInfoCard(isDark),
                const SizedBox(height: 120), // Bottom padding for scroll
              ],
            ),
          ),
          if (_isSaving)
            Container(
              color: AppColors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, bool isDark) {
    return AppBar(
      backgroundColor: AppColors.transparent,
      elevation: 0,
      leading: Center(
        child: TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'İptal',
            style: TextStyle(
              color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      leadingWidth: 80,
      title: Text(
        'Profili Düzenle',
        style: TextStyle(
          color: isDark ? AppColors.white : AppColors.lightHeading,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
      centerTitle: true,
      actions: [
        TextButton(
          onPressed: _isSaving ? null : _handleSave,
          child: const Text(
            'Kaydet',
            style: TextStyle(
              color: AppColors.lightPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildMainInfoCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(isDark),
      child: Column(
        children: [
          AvatarPickerField(
            avatarUrl: _profile?.avatarUrl,
            isDark: isDark,
            onTap: _pickAvatar,
          ),
          const SizedBox(height: 24),
          ProfileTextField(label: 'AD SOYAD', controller: _nameController, isDark: isDark),
          const SizedBox(height: 20),
          ProfileTextArea(label: 'BİYO', controller: _bioController, isDark: isDark),
          const SizedBox(height: 20),
          InterestsEditor(
            selectedInterests: _selectedInterests,
            allInterests: _allInterests,
            isDark: isDark,
            onRemove: (id) => setState(() => _selectedInterests.remove(id)),
            onAdd: (interests) => setState(() {}),
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 24),
          ProfileDropdown<int>(
            label: 'ÜNİVERSİTE',
            value: _selectedUniversityId,
            items: _universities.map((e) => DropdownMenuItem<int>(
              value: e.id,
              child: Text(e.name, overflow: TextOverflow.ellipsis),
            )).toList(),
            onChanged: (val) => setState(() => _selectedUniversityId = val),
            isDark: isDark,
          ),
          const SizedBox(height: 20),
          ProfileDropdown<int>(
            label: 'BÖLÜM',
            value: _selectedDepartmentId,
            items: _departments.map((e) => DropdownMenuItem<int>(
              value: e.id,
              child: Text(e.name, overflow: TextOverflow.ellipsis),
            )).toList(),
            onChanged: (val) => setState(() => _selectedDepartmentId = val),
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration(bool isDark) {
    return BoxDecoration(
      color: isDark ? AppColors.darkSurface.withOpacity(0.8) : AppColors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: isDark ? AppColors.lightBody : AppColors.lightSurface),
      boxShadow: [
        BoxShadow(color: AppColors.black.withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 4)),
      ],
    );
  }
}
