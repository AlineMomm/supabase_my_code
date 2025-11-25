class Book {
  final String? id;
  final String title;
  final String? author;
  final DateTime startDate;
  final DateTime? endDate;
  final int rating;
  final String? review;
  final String userId;
  final DateTime createdAt;

  Book({
    this.id,
    required this.title,
    this.author,
    required this.startDate,
    this.endDate,
    required this.rating,
    this.review,
    required this.userId,
    required this.createdAt,
  });

  int get readingDays {
    final end = endDate ?? DateTime.now();
    return end.difference(startDate).inDays;
  }

  factory Book.fromMap(Map<String, dynamic> data, String id) {
    return Book(
      id: id,
      title: data['title'] ?? '',
      author: data['author'],
      startDate: DateTime.parse(data['start_date']),
      endDate:
          data['end_date'] != null ? DateTime.parse(data['end_date']) : null,
      rating: data['rating'] ?? 0,
      review: data['review'],
      userId: data['user_id'] ?? '',
      createdAt: DateTime.parse(data['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'rating': rating,
      'review': review,
      'user_id': userId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
