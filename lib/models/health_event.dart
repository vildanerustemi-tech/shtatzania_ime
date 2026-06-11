class HealthEvent {
  final String id;
  final String date; // Formati "MM-DD"
  final String title;
  final String description;
  final String content;
  final String category;
  final String? source;
  final DateTime? lastUpdated;

  HealthEvent({
    required this.id,
    required this.date,
    required this.title,
    required this.description,
    required this.content,
    required this.category,
    this.source,
    this.lastUpdated,
  });

  factory HealthEvent.fromJson(Map<String, dynamic> json) {
    return HealthEvent(
      id: json['id'] ?? '',
      date: json['date'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      content: json['content'] ?? '',
      category: json['category'] ?? 'Shëndeti',
      source: json['source'],
      lastUpdated: json['lastUpdated'] != null 
          ? DateTime.tryParse(json['lastUpdated'].toString()) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'title': title,
      'description': description,
      'content': content,
      'category': category,
      'source': source,
      'lastUpdated': lastUpdated?.toIso8601String(),
    };
  }
}
