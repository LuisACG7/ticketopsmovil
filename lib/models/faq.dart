class FaqItem {
  final String id;
  final String categoryId;
  final String title;
  final String content;

  FaqItem({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.content,
  });

  factory FaqItem.fromMap(Map<String, dynamic> map, String documentId) {
    return FaqItem(
      id: documentId,
      categoryId: map['categoryId'] ?? '',
      title: map['title'] ?? '',
      content: map['content'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'categoryId': categoryId,
      'title': title,
      'content': content,
    };
  }
}