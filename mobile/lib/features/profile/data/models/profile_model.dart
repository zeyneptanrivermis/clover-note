class ProfileModel {
  final String? id;
  final String? name;
  final String? surname;
  final String? username;
  final String? avatarUrl;
  final String? bio;
  final int? universite;
  final int? departman;
  final String? departmentName;
  final String? universityName;
  final List<int>? interests;
  final List<String>? interestNames;
  final int? followerCount;
  final int? followingCount;
  final int? followStatus;
  final bool isPrivate;
  final String? userName;
  final String? id;

  String get fullName => '${name ?? ''} ${surname ?? ''}'.trim();

  ProfileModel({
    this.name,
    this.surname,
    this.username,
    this.avatarUrl,
    this.bio,
    this.universite,
    this.departman,
    this.departmentName,
    this.universityName,
    this.interests,
    this.interestNames,
    this.followerCount,
    this.followingCount,
    this.followStatus,
    this.isPrivate = false,
<<<<<<< Updated upstream
    this.userName,
=======
>>>>>>> Stashed changes
    this.id,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String? ?? json['Id'] as String?,
      name: json['name'] as String? ?? json['firstName'] as String? ?? json['FirstName'] as String?,
      surname: json['surname'] as String? ?? json['lastName'] as String? ?? json['LastName'] as String?,
      username: json['username'] as String? ?? json['userName'] as String? ?? json['UserName'] as String?,
      avatarUrl: (json['avatarUrl'] ?? json['imageUrl'] ?? json['profileImage'] ?? json['photoUrl'] ?? json['photo'] ?? json['AvatarUrl']) as String?,
      bio: (json['bio'] ?? json['Bio']) as String?,
      universite: _parseInt(json['universite'] ?? json['university'] ?? json['University']),
      departman: _parseInt(json['departman'] ?? json['department'] ?? json['Department']),
      departmentName: json['departmentName'] as String? ?? json['departmanName'] as String? ?? json['department'] as String? ?? json['Department'] as String?,
      universityName: json['universityName'] as String? ?? json['universiteName'] as String? ?? json['university'] as String? ?? json['University'] as String?,
      interestNames: (json['interests'] ?? json['userInterests'] ?? json['interestIds'] ?? json['interestList'] ?? json['Interests']) is List ? (json['interests'] ?? json['userInterests'] ?? json['interestIds'] ?? json['interestList'] ?? json['Interests'] as List).whereType<String>().toList() : null,
      interests: ((json['interests'] ?? json['userInterests'] ?? json['interestIds'] ?? json['interestList'] ?? json['Interests']) as List<dynamic>?)?.map((e) {
        if (e is int) return e;
        if (e is String) return int.tryParse(e) ?? -1;
        if (e is Map<String, dynamic>) {
          return (e['id'] ?? e['interestId'] ?? e['idInterest']) as int? ?? -1;
        }
        return -1;
      }).where((id) => id != -1).toList(),
      followerCount: json['followerCount'] as int? ?? json['FollowerCount'] as int?,
      followingCount: json['followingCount'] as int? ?? json['FollowingCount'] as int?,
      followStatus: json['followStatus'] as int? ?? json['FollowStatus'] as int?,
      isPrivate: json['isPrivate'] as bool? ?? json['IsPrivate'] as bool? ?? false,
      userName: json['userName'] as String? ?? json['username'] as String? ?? json['UserName'] as String? ?? json['Username'] as String?,
      id: json['id'] as String? ?? json['userId'] as String? ?? json['Id'] as String? ?? json['UserId'] as String?,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'surname': surname,
      'username': username,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'universite': universite,
      'departman': departman,
      'isPrivate': isPrivate,
    };
  }
}
