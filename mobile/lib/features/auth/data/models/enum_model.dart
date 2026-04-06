class EnumModel {
  final int id;
  final String name;

  const EnumModel({required this.id, required this.name});

  factory EnumModel.fromJson(Map<String, dynamic> json) {
    return EnumModel(
      id: (json['id'] ?? json['Id']) as int? ?? 0,
      name: (json['name'] ?? json['Name']) as String? ?? 'Bilinmiyor',
    );
  }
}







