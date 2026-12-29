import 'dart:convert';

import 'package:zeina/_core/_core.dart';

class Rating {
  Rating({
    required this.totalReview,
    required this.avgRating,
    required this.review,
  });

  factory Rating.fromJson(String source) => Rating.fromMap(json.decode(source));

  factory Rating.fromMap(Map<String, dynamic> map) {
    return Rating(
      totalReview: intFromAny(map['total_review']),
      avgRating: map['avg_rating']?.toDouble() ?? 0.0,
      review: map['review'].isEmpty ? [] : List<Review>.from(map['review']?.map((x) => Review.fromMap(x))),
    );
  }

  final double avgRating;
  final List<Review> review;
  final int totalReview;

  Map<String, dynamic> toMap() {
    return {
      'total_review': totalReview,
      'avg_rating': avgRating,
      'review': review.map((e) => e.toMap()).toList(),
    };
  }

  String toJson() => json.encode(toMap());
}

class Review {
  Review({
    this.id = 0,
    this.isMine = false,
    required this.user,
    required this.profile,
    required this.rating,
    required this.review,
  });

  factory Review.fromJson(String source) => Review.fromMap(json.decode(source));

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      id: intFromAny(map['id']),
      isMine: map['is_mine'] == true,
      profile: map['profile'] ?? '',
      rating: intFromAny(map['rating']),
      review: map['review'] ?? '',
      user: map['user'] ?? '',
    );
  }

  /// 0 when the server is too old to send it.
  final int id;
  final bool isMine;
  final String profile;
  final int rating;
  final String review;
  final String user;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'is_mine': isMine,
      'user': user,
      'profile': profile,
      'rating': rating,
      'review': review,
    };
  }

  String toJson() => json.encode(toMap());
}

class ReviewPostData {
  ReviewPostData({
    required this.uid,
    required this.review,
    required this.rate,
  });

  final int rate;
  final String review;
  final String uid;

  Map<String, dynamic> toMap() {
    final result = <String, dynamic>{};

    result.addAll({'rate': rate});
    result.addAll({'review': review});
    result.addAll({'product_uid': uid});

    return result;
  }

  ReviewPostData copyWith({
    int? rate,
    String? review,
    String? uid,
  }) {
    return ReviewPostData(
      rate: rate ?? this.rate,
      review: review ?? this.review,
      uid: uid ?? this.uid,
    );
  }
}
