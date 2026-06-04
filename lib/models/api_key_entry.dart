class ApiKeyEntry {
  const ApiKeyEntry({
    required this.id,
    required this.name,
    required this.apiKey,
  });

  final String id;
  final String name;
  final String apiKey;

  ApiKeyEntry copyWith({String? name, String? apiKey}) {
    return ApiKeyEntry(
      id: id,
      name: name ?? this.name,
      apiKey: apiKey ?? this.apiKey,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'apiKey': apiKey};
  }

  factory ApiKeyEntry.fromJson(Map<String, dynamic> json) {
    return ApiKeyEntry(
      id: json['id'] as String,
      name: json['name'] as String,
      apiKey: json['apiKey'] as String,
    );
  }
}
