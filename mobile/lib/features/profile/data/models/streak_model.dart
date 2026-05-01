class ContributionDayModel {
  final DateTime date;
  final int count;
  final int noteCount;
  final int postCount;
  final int commentCount;
  final int repositoryCount;

  const ContributionDayModel({
    required this.date,
    required this.count,
    required this.noteCount,
    required this.postCount,
    required this.commentCount,
    required this.repositoryCount,
  });

  factory ContributionDayModel.fromJson(Map<String, dynamic> json) {
    return ContributionDayModel(
      date: DateTime.parse(json['date'] as String),
      count: (json['count'] as num?)?.toInt() ?? 0,
      noteCount: (json['noteCount'] as num?)?.toInt() ?? 0,
      postCount: (json['postCount'] as num?)?.toInt() ?? 0,
      commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
      repositoryCount: (json['repositoryCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class StreakModel {
  final int currentStreak;
  final int bestStreak;
  final int todayCount;
  final List<ContributionDayModel> history;

  const StreakModel({
    required this.currentStreak,
    required this.bestStreak,
    required this.todayCount,
    required this.history,
  });

  factory StreakModel.fromJson(Map<String, dynamic> json) {
    final historyList = (json['history'] as List<dynamic>? ?? [])
        .map((e) => ContributionDayModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return StreakModel(
      currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
      bestStreak: (json['bestStreak'] as num?)?.toInt() ?? 0,
      todayCount: (json['todayCount'] as num?)?.toInt() ?? 0,
      history: historyList,
    );
  }

  List<ContributionDayModel> get lastSevenDays {
    if (history.isEmpty) return [];
    final start = history.length > 7 ? history.length - 7 : 0;
    return history.sublist(start);
  }
}
