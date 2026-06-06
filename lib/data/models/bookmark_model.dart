class BookmarkModel {
  final String id;
  final String url;
  final String? title;
  final String? favicon;
  final String createdAt;

  BookmarkModel({
    required this.id,
    required this.url,
    this.title,
    this.favicon,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'url': url,
      'title': title,
      'favicon': favicon,
      'created_at': createdAt,
    };
  }

  factory BookmarkModel.fromMap(Map<String, dynamic> map) {
    return BookmarkModel(
      id: map['id'] as String,
      url: map['url'] as String,
      title: map['title'] as String?,
      favicon: map['favicon'] as String?,
      createdAt: map['created_at'] as String,
    );
  }
}
