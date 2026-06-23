class Category {
  final int id;
  final String name;
  final String color; // Hex string (e.g. #FF0000)
  final String icon;  // Icon key (e.g. local_cafe)
  final bool isDefault;

  Category({
    required this.id,
    required this.name,
    required this.color,
    required this.icon,
    required this.isDefault,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      name: json['name'] as String,
      color: json['color'] as String,
      icon: json['icon'] as String,
      isDefault: json['default'] as bool? ?? false,
    );
  }
}
