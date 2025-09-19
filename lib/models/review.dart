class Review {
  final String id;
  final String fromUserId;
  final String fromUserName;
  final String toUserId;
  final String jobId;
  final String jobTitle;
  final double rating;
  final String comment;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.fromUserId,
    required this.fromUserName,
    required this.toUserId,
    required this.jobId,
    required this.jobTitle,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'],
      fromUserId: json['from_user_id'],
      fromUserName: json['from_user_name'],
      toUserId: json['to_user_id'],
      jobId: json['job_id'],
      jobTitle: json['job_title'],
      rating: json['rating'].toDouble(),
      comment: json['comment'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'from_user_id': fromUserId,
      'from_user_name': fromUserName,
      'to_user_id': toUserId,
      'job_id': jobId,
      'job_title': jobTitle,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
    };
  }
}