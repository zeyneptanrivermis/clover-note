import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/features/auth/data/models/enum_model.dart';
import 'package:mobile/features/auth/data/repositories/enum_repository.dart';
import 'package:mobile/shared/ui/base/base.dart';
import 'package:mobile/shared/ui/domain/user/user.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/profile/data/repositories/profile_repository.dart';
import 'package:mobile/core/router/app_router.dart';
import 'package:mobile/core/network/interceptors/error_interceptor.dart';
import 'package:mobile/features/profile/data/models/profile_model.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CompleteProfilePage extends StatefulWidget {
  const CompleteProfilePage({super.key});

  @override
  State<CompleteProfilePage> createState() => _CompleteProfilePageState();
}

class _CompleteProfilePageState extends State<CompleteProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _surnameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();

  int? _selectedUniversityId;
  int? _selectedDepartmentId;
  final List<int> _selectedInterests = [];

  final EnumRepository _enumRepository = EnumRepository();
  final ProfileRepository _profileRepository = ProfileRepository();

  List<EnumModel> _universities = [];
  List<EnumModel> _departments = [];
  List<EnumModel> _allInterests = [];
  bool _enumsLoading = true;

  XFile? _pickedImage;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadEnums();
  }

  Future<void> _loadEnums() async {
    try {
      final unis = await _enumRepository.getUniversities();
      final depts = await _enumRepository.getDepartments();
      final ints = await _enumRepository.getInterests();
      setState(() {
        _universities = unis;
        _departments = depts;
        _allInterests = ints;
        _enumsLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _enumsLoading = false);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1000,
        maxHeight: 1000,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() => _pickedImage = image);
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppColors.n0,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.n200,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Profil FotoÄŸrafÄ± SeÃ§',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.lightHeading,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildSourceItem(
                    icon: Icons.camera_alt_rounded,
                    label: 'Kamera',
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.camera);
                    },
                  ),
                  _buildSourceItem(
                    icon: Icons.photo_library_rounded,
                    label: 'Galeri',
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.gallery);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSourceItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.successPrimary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.successPrimary, size: 32),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBody,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _surnameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _handleCompleteProfile() async {
    setState(() => _isLoading = true);

    try {
      String? avatarUrl;
      if (_pickedImage != null) {
        avatarUrl = await _profileRepository.uploadAvatar(_pickedImage!);
      }

      // Update basic profile
      await _profileRepository.updateProfile(
        ProfileModel(
          name: _nameController.text.trim(),
          surname: _surnameController.text.trim(),
          bio: _bioController.text.isNotEmpty ? _bioController.text : null,
          universite: _selectedUniversityId,
          departman: _selectedDepartmentId,
          avatarUrl: avatarUrl,
        ),
      );

      // Update interests separately
      if (_selectedInterests.isNotEmpty) {
        await _profileRepository.updateInterests(_selectedInterests);
      }

      if (mounted) _showSuccessDialog();
    } catch (e) {
      if (mounted) {
        final message = e is ApiException ? e.message : 'Bir hata oluÅŸtu.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppColors.statusError,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: AppColors.transparent,
        elevation: 0,
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: AppColors.n0,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: AppColors.successPrimary,
                size: 80,
              ),
              const SizedBox(height: 24),
              const Text(
                'HoÅŸ Geldin!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.lightHeading,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Profilin baÅŸarÄ±yla oluÅŸturuldu. Akademik yolculuÄŸun baÅŸlÄ±yor.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.lightSubtle,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              AppButton(
                text: 'Hadi BaÅŸlayalÄ±m',
                onPressed: () {
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil(AppRouter.home, (route) => false);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        brightness: Brightness.light, // Force light components for this page
      ),
      child: Scaffold(
        backgroundColor: AppColors.lightBackground,
        appBar: AppBar(
          backgroundColor: AppColors.lightBackground,
          elevation: 0,
          leading: const SizedBox(width: 48),
          title: Text(
            'CloverNote',
            style: TextStyle(
              color: AppColors.successPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          centerTitle: false,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Profili Tamamla',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.lightHeading,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Akademik yolculuÄŸuna baÅŸlamadan Ã¶nce seni biraz tanÄ±yalÄ±m.',
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.lightSubtle,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 32),

              AvatarPicker(
                localPath: _pickedImage?.path,
                onTap: _showImageSourceDialog,
              ),

              const SizedBox(height: 48),

              _buildTextField('Ad', _nameController, hint: 'AdÄ±nÄ±zÄ± giriniz'),
              const SizedBox(height: 24),
              _buildTextField('Soyad', _surnameController, hint: 'SoyadÄ±nÄ±zÄ± giriniz'),
              const SizedBox(height: 24),

              AppDropdown<int>(
                label: 'Ãœniversite',
                hintText: _enumsLoading ? 'YÃ¼kleniyor...' : 'Ãœniversite SeÃ§iniz',
                value: _selectedUniversityId,
                items: _universities.map((uni) {
                  return DropdownMenuItem(
                    value: uni.id,
                    child: Text(uni.name, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: (value) {
                  if (!_enumsLoading)
                    setState(() => _selectedUniversityId = value);
                },
              ),

              const SizedBox(height: 24),

              AppDropdown<int>(
                label: 'BÃ¶lÃ¼m',
                hintText: _enumsLoading ? 'YÃ¼kleniyor...' : 'BÃ¶lÃ¼m SeÃ§iniz',
                value: _selectedDepartmentId,
                items: _departments.map((dept) {
                  return DropdownMenuItem(
                    value: dept.id,
                    child: Text(dept.name, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: (value) {
                  if (!_enumsLoading)
                    setState(() => _selectedDepartmentId = value);
                },
              ),

              const SizedBox(height: 24),

              // INTERESTS SECTION
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Ä°lgi AlanlarÄ±',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightHeading,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _enumsLoading 
                ? const Center(child: CircularProgressIndicator())
                : Wrap(
                    spacing: 8,
                    runSpacing: 12,
                    children: _allInterests.map((interest) {
                      final isSelected = _selectedInterests.contains(interest.id);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedInterests.remove(interest.id);
                            } else {
                              _selectedInterests.add(interest.id);
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.successPrimary : AppColors.n0,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? AppColors.successPrimary : AppColors.lightBorder,
                            ),
                          ),
                          child: Text(
                            interest.name,
                            style: TextStyle(
                              color: isSelected ? AppColors.n0 : AppColors.lightBody,
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

              const SizedBox(height: 32),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'HakkÄ±nda (Biyografi)',
                    style: TextStyle(
                      color: AppColors.lightHeading,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _bioController,
                    maxLines: 4,
                    maxLength: 150,
                    style: const TextStyle(
                      color: AppColors.lightHeading,
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Kendinden kÄ±saca bahset...',
                      hintStyle: const TextStyle(
                        color: AppColors.lightSubtle,
                        fontSize: 15,
                      ),
                      filled: true,
                      fillColor: AppColors.n0,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(color: AppColors.lightBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(color: AppColors.lightBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(color: AppColors.successPrimary, width: 1.5),
                      ),
                      contentPadding: const EdgeInsets.all(20),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 64),

              // Use success color for the main button as per user's preference
              AppButton(
                text: 'YolculuÄŸa BaÅŸla',
                onPressed: _handleCompleteProfile,
                isLoading: _isLoading,
              ),

              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {String? hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.lightHeading,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: controller,
          style: const TextStyle(
            color: AppColors.lightHeading,
            fontSize: 16,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: AppColors.lightSubtle,
              fontSize: 15,
            ),
            filled: true,
            fillColor: AppColors.n0,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(color: AppColors.lightBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(color: AppColors.lightBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(color: AppColors.successPrimary, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
        ),
      ],
    );
  }
}









