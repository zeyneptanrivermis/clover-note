import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/features/profile/data/models/profile_model.dart';
import 'package:mobile/features/profile/data/repositories/profile_repository.dart';
import 'package:mobile/features/auth/data/models/enum_model.dart';

enum ProfileStatus { initial, loading, success, error }

class ProfileState {
  final ProfileStatus status;
  final ProfileModel? profile;
  final List<EnumModel> universities;
  final List<EnumModel> departments;
  final String? errorMessage;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.profile,
    this.universities = const [],
    this.departments = const [],
    this.errorMessage,
  });

  ProfileState copyWith({
    ProfileStatus? status,
    ProfileModel? profile,
    List<EnumModel>? universities,
    List<EnumModel>? departments,
    String? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      universities: universities ?? this.universities,
      departments: departments ?? this.departments,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class ProfileController extends ChangeNotifier {
  final ProfileRepository _repository;

  ProfileController({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepository();

  ProfileState _state = const ProfileState();
  ProfileState get state => _state;

  Future<void> loadInitialData() async {
    _state = _state.copyWith(status: ProfileStatus.loading);
    notifyListeners();

    try {
      final profile = await _repository.getProfile();
      final universities = await _repository.getUniversities();
      final departments = await _repository.getDepartments();

      _state = _state.copyWith(
        status: ProfileStatus.success,
        profile: profile,
        universities: universities,
        departments: departments,
      );
    } catch (e) {
      _state = _state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.toString(),
      );
    }
    notifyListeners();
  }

  Future<bool> updateBio(String bio) async {
    try {
      final updatedProfile = ProfileModel(bio: bio);
      await _repository.updateProfile(updatedProfile);
      _state = _state.copyWith(
        profile: ProfileModel(
          avatarUrl: _state.profile?.avatarUrl,
          bannerUrl: _state.profile?.bannerUrl,
          bio: bio,
          universite: _state.profile?.universite,
          departman: _state.profile?.departman,
          interests: _state.profile?.interests,
        ),
      );
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateInterests(List<int> interests) async {
    try {
      await _repository.updateInterests(interests);
      _state = _state.copyWith(
        profile: ProfileModel(
          avatarUrl: _state.profile?.avatarUrl,
          bannerUrl: _state.profile?.bannerUrl,
          bio: _state.profile?.bio,
          universite: _state.profile?.universite,
          departman: _state.profile?.departman,
          interests: interests,
        ),
      );
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> uploadAvatar(XFile file) async {
    try {
      final url = await _repository.uploadAvatar(file);
      _state = _state.copyWith(
        profile: ProfileModel(
          avatarUrl: url,
          bannerUrl: _state.profile?.bannerUrl,
          bio: _state.profile?.bio,
          universite: _state.profile?.universite,
          departman: _state.profile?.departman,
          interests: _state.profile?.interests,
        ),
      );
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> uploadBanner(XFile file) async {
    try {
      final url = await _repository.uploadBanner(file);
      _state = _state.copyWith(
        profile: ProfileModel(
          avatarUrl: _state.profile?.avatarUrl,
          bannerUrl: url,
          bio: _state.profile?.bio,
          universite: _state.profile?.universite,
          departman: _state.profile?.departman,
          interests: _state.profile?.interests,
        ),
      );
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteAccount() async {
    try {
      await _repository.deleteAccount();
      return true;
    } catch (e) {
      return false;
    }
  }
}








