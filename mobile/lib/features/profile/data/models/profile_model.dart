class ProfileModel {
  final String? name;
  final String? surname;
  final String? avatarUrl;
  final String? bio;
  final int? universite;
  final int? departman;
  final String? departmentName;
  final String? universityName;
  final List<int>? interests;

  ProfileModel({
    this.name,
    this.surname,
    this.avatarUrl,
    this.bio,
    this.universite,
    this.departman,
    this.departmentName,
    this.universityName,
    this.interests,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      name: json['name'] as String? ?? json['firstName'] as String?,
      surname: json['surname'] as String? ?? json['lastName'] as String?,
      avatarUrl: (json['avatarUrl'] ?? json['imageUrl'] ?? json['profileImage'] ?? json['photoUrl'] ?? json['photo']) as String?,
      bio: json['bio'] as String?,
      universite: json['universite'] as int? ?? json['university'] as int?,
      departman: json['departman'] as int? ?? json['department'] as int?,
      departmentName: json['departmentName'] as String? ?? json['departmanName'] as String?,
      universityName: json['universityName'] as String? ?? json['universiteName'] as String?,
      interests: ((json['interests'] ?? json['userInterests'] ?? json['interestIds'] ?? json['interestList']) as List<dynamic>?)?.map((e) {
        if (e is int) return e;
        if (e is String) return int.tryParse(e) ?? -1;
        if (e is Map<String, dynamic>) {
          return (e['id'] ?? e['interestId'] ?? e['idInterest']) as int? ?? -1;
        }
        return -1;
      }).where((id) => id != -1).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (name != null) 'name': name,
      if (surname != null) 'surname': surname,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      if (bio != null) 'bio': bio,
      if (universite != null) 'universite': universite,
      if (departman != null) 'departman': departman,
    };
  }
}
