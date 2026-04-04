class EnumModel {
  final int id;
  final String name;

  const EnumModel({required this.id, required this.name});

  factory EnumModel.fromJson(Map<String, dynamic> json) {
    return EnumModel(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}







