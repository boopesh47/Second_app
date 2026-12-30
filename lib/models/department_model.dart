class DepartmentModel {
  final String id;
  final String name;
  final String description;
  final bool isActive;

  const DepartmentModel({
    required this.id,
    required this.name,
    required this.description,
    this.isActive = true,
  });

  factory DepartmentModel.fromMap(Map<String, dynamic> map, String id) {
    return DepartmentModel(
      id: id,
      name: (map['name'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      isActive: (map['isActive'] ?? true) as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'isActive': isActive,
    };
  }
}
