class AiSuggestion {
  const AiSuggestion({
    required this.styleName,
    required this.description,
    required this.barberNote,
    required this.recommendedServices,
  });

  final String styleName;
  final String description;
  final String barberNote;
  final List<String> recommendedServices;

  Map<String, dynamic> toJson() {
    return {
      'styleName': styleName,
      'description': description,
      'barberNote': barberNote,
      'recommendedServices': recommendedServices,
    };
  }

  factory AiSuggestion.fromJson(Map<String, dynamic> json) {
    final rawServices = (json['recommendedServices'] as List?) ?? const [];
    return AiSuggestion(
      styleName: json['styleName'] as String? ?? 'Klassik Fade',
      description: json['description'] as String? ?? '',
      barberNote: json['barberNote'] as String? ?? '',
      recommendedServices: rawServices.map((e) => e.toString()).toList(),
    );
  }
}
