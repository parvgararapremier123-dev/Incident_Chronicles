class UserMastery {
  final String userId;
  final String tagId;
  final String? tagName;
  final int totalAttempts;
  final int successfulAttempts;

  UserMastery({
    required this.userId,
    required this.tagId,
    this.tagName,
    this.totalAttempts = 0,
    this.successfulAttempts = 0,
  });

  double get accuracyPercentage {
    if (totalAttempts == 0) return 0.0;
    return (successfulAttempts / totalAttempts) * 100;
  }

  factory UserMastery.fromJson(Map<String, dynamic> json) {
    return UserMastery(
      userId: (json['userId'] ?? 'unknown').toString(),
      tagId: (json['tagId'] ?? 'unknown').toString(),
      tagName: json['tagName']?.toString(),
      totalAttempts: json['totalAttempts'] != null ? int.parse(json['totalAttempts'].toString()) : 0,
      successfulAttempts: json['successfulAttempts'] != null ? int.parse(json['successfulAttempts'].toString()) : 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'tagId': tagId,
      'tagName': tagName,
      'totalAttempts': totalAttempts,
      'successfulAttempts': successfulAttempts,
    };
  }
}
