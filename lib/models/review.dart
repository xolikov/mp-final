class Review {
  const Review({
    required this.id,
    required this.bookingId,
    required this.rating,
    required this.comment,
    required this.authorName,
    required this.createdAt,
  });

  final int id;
  final int bookingId;
  final int rating;
  final String? comment;
  final String authorName;
  final DateTime createdAt;

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: (json['id'] as num).toInt(),
      bookingId: (json['bookingId'] as num).toInt(),
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String?,
      authorName: json['authorName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
    );
  }
}
