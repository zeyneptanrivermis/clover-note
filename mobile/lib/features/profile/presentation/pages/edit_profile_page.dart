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
<<<<<<< Updated upstream
import '../widgets/edit_profile/avatar_picker_field.dart';
import '../widgets/edit_profile/interests_editor.dart';
import '../widgets/edit_profile/profile_text_fields.dart';
=======
import '../../../../core/network/interceptors/error_interceptor.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
>>>>>>> Stashed changes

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

<<<<<<< Updated upstream
=======
  bool _isPrivateProfile = false;

>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
          const SnackBar(content: Text('Profil başarıyla güncellendi.')),
=======
          const SnackBar(content: Text('Başarıyla güncellendi.')),
>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
                const SizedBox(height: 120), // Bottom padding for scroll
=======
                const SizedBox(height: 24),
                _buildInterestsCard(isDark),
                const SizedBox(height: 48),
>>>>>>> Stashed changes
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
      backgroundColor: Colors.transparent,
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
<<<<<<< Updated upstream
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
=======
          _buildTextArea('BİYO', _bioController, isDark),
          const SizedBox(height: 20),
          _buildDropdown<int>(
            'ÜNİVERSİTE',
            _selectedUniversityId,
            _universities.map((e) => DropdownMenuItem<int>(
>>>>>>> Stashed changes
              value: e.id,
              child: Text(e.name, overflow: TextOverflow.ellipsis),
            )).toList(),
            onChanged: (val) => setState(() => _selectedUniversityId = val),
            isDark: isDark,
          ),
          const SizedBox(height: 20),
<<<<<<< Updated upstream
          ProfileDropdown<int>(
            label: 'BÖLÜM',
            value: _selectedDepartmentId,
            items: _departments.map((e) => DropdownMenuItem<int>(
=======
          _buildDropdown<int>(
            'BÖLÜM',
            _selectedDepartmentId,
            _departments.map((e) => DropdownMenuItem<int>(
>>>>>>> Stashed changes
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

<<<<<<< Updated upstream
=======
  Widget _buildAvatarPicker(bool isDark) {
    return Column(
      children: [
        GestureDetector(
          onTap: _pickAvatar,
          child: Stack(
            children: [
              Container(
                height: 96,
                width: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? AppColors.lightBody : AppColors.white,
                    width: 4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black.withOpacity(0.05),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.lightSurface,
                  backgroundImage: (_profile?.avatarUrl != null && _profile!.avatarUrl!.isNotEmpty)
                      ? NetworkImage(_profile!.avatarUrl!)
                      : null,
                  child: (_profile?.avatarUrl == null || _profile!.avatarUrl!.isEmpty)
                      ? const Icon(Icons.person, size: 50, color: Colors.grey)
                      : null,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.lightPrimary,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.lightPrimary.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.photo_camera,
                    size: 14,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'AVATARI DEĞİŞTİR',
          style: TextStyle(
            color: AppColors.lightSubtle,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.lightSubtle,
              letterSpacing: 1,
            ),
          ),
        ),
        TextField(
          controller: controller,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            filled: true,
            fillColor: isDark ? AppColors.darkSurface : AppColors.lightBackground,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: isDark ? AppColors.lightBody : AppColors.lightBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: isDark ? AppColors.lightBody : AppColors.lightBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.lightPrimary, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildTextArea(String label, TextEditingController controller, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.lightSubtle,
              letterSpacing: 1,
            ),
          ),
        ),
        TextField(
          controller: controller,
          maxLines: 3,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            filled: true,
            fillColor: isDark ? AppColors.darkSurface : AppColors.lightBackground,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: isDark ? AppColors.lightBody : AppColors.lightBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: isDark ? AppColors.lightBody : AppColors.lightBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.lightPrimary, width: 1.5),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown<T>(String label, T? value, List<DropdownMenuItem<T>> items, Function(T?) onChanged, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.lightSubtle,
              letterSpacing: 1,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isDark ? AppColors.lightBody : AppColors.lightBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.expand_more, color: AppColors.lightSubtle),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.white : AppColors.lightHeading,
              ),
              dropdownColor: isDark ? AppColors.darkSurface : AppColors.white,
              onChanged: onChanged,
              items: items,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInterestsCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader('İlgi Alanları', Icons.label, isDark),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._selectedInterests.map((interestId) {
                final interest = _allInterests.firstWhere(
                  (i) => i.id == interestId,
                  orElse: () => EnumModel(id: interestId, name: "Unknown"),
                );
                return _buildInterestChip(interest.name, interest.id, isDark);
              }),
              _buildAddInterestChip(isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInterestChip(String label, int id, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.lightPrimary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.lightPrimary.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.lightPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => setState(() => _selectedInterests.remove(id)),
            child: const Icon(Icons.close, size: 14, color: AppColors.lightPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildAddInterestChip(bool isDark) {
    return GestureDetector(
      onTap: () => _showAddInterestsDialog(isDark),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: isDark ? AppColors.lightBody : AppColors.lightBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add, size: 14, color: AppColors.lightSubtle),
            const SizedBox(width: 6),
            const Text(
              'Yeni Ekle',
              style: TextStyle(color: AppColors.lightSubtle, fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddInterestsDialog(bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('İlgi Alanı Ekle', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _allInterests.map((interest) {
                          final isSelected = _selectedInterests.contains(interest.id);
                          return GestureDetector(
                            onTap: () {
                              setModalState(() {
                                if (isSelected) {
                                  _selectedInterests.remove(interest.id);
                                } else {
                                  _selectedInterests.add(interest.id);
                                }
                              });
                              setState(() {});
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.lightPrimary : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.lightPrimary),
                              ),
                              child: Text(
                                interest.name,
                                style: TextStyle(color: isSelected ? AppColors.white : AppColors.lightPrimary),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Tamam')),
                ],
              ),
            );
          }
        );
      },
    );
  }

  Widget _buildCardHeader(String title, IconData icon, bool isDark, {Color color = AppColors.lightPrimary}) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: isDark ? AppColors.white : AppColors.lightHeading,
          ),
        ),
      ],
    );
  }

>>>>>>> Stashed changes
  BoxDecoration _cardDecoration(bool isDark) {
    return BoxDecoration(
      color: isDark ? AppColors.darkSurface.withOpacity(0.8) : AppColors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: isDark ? AppColors.lightBody : AppColors.lightSurface),
<<<<<<< Updated upstream
      boxShadow: [
        BoxShadow(color: AppColors.black.withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 4)),
      ],
=======
      boxShadow: [BoxShadow(color: AppColors.black.withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 4))],
>>>>>>> Stashed changes
    );
  }
}
