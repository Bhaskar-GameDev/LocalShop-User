class Review {
  const Review({
    required this.author,
    required this.rating,
    required this.comment,
    required this.timeLabel,
  });

  final String author;
  final double rating;
  final String comment;
  final String timeLabel;

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      author: json['author'] as String,
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'] as String,
      timeLabel: json['timeLabel'] as String,
    );
  }
}
