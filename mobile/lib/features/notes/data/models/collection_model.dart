class CollectionModel {
  final String id;
  final String name;
  final bool isPublic;
  final int noteCount;
  final List<String> previews;

  CollectionModel({
    required this.id,
    required this.name,
    this.isPublic = false,
    required this.noteCount,
    required this.previews,
  });

  factory CollectionModel.fromJson(Map<String, dynamic> json) {
    return CollectionModel(
      id: json['id'] as String,
      name: json['name'] as String,
      isPublic: json['isPublic'] as bool? ?? false,
      noteCount: json['noteCount'] as int? ?? 0,
      previews: (json['previews'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }
}
