class Category {
  const Category({
    required this.id,
    required this.label,
    required this.visualKey,
    required this.shortDescription,
  });

  final String id;
  final String label;
  final String visualKey;
  final String shortDescription;

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      label: json['label'] as String,
      visualKey: json['visualKey'] as String,
      shortDescription: json['shortDescription'] as String,
    );
  }
}
