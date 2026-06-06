class HistoryModel {
  final String id;
  final String url;
  final String? title;
  final String visitedAt;
  final String? favicon;

  HistoryModel({
    required this.id,
    required this.url,
    this.title,
    required this.visitedAt,
    this.favicon,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'url': url,
      'title': title,
      'visited_at': visitedAt,
      'favicon': favicon,
    };
  }

  factory HistoryModel.fromMap(Map<String, dynamic> map) {
    return HistoryModel(
      id: map['id'] as String,
      url: map['url'] as String,
      title: map['title'] as String?,
      visitedAt: map['visited_at'] as String,
      favicon: map['favicon'] as String?,
    );
  }
}
