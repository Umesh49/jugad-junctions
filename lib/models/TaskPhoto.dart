class TaskPhoto {
  final int? photoId;
  final int bookingId;
  final int providerId;
  final String photoType;
  final String photoUrl;
  final DateTime? uploadedAt;

  TaskPhoto({
    this.photoId,
    required this.bookingId,
    required this.providerId,
    required this.photoType,
    required this.photoUrl,
    this.uploadedAt,
  });

  factory TaskPhoto.fromJson(Map<String, dynamic> json) {
    return TaskPhoto(
      photoId: json['photoId'],
      bookingId: json['bookingId'],
      providerId: json['providerId'],
      photoType: json['photoType'],
      photoUrl: json['photoUrl'],
      uploadedAt: json['uploadedAt'] != null
          ? DateTime.parse(json['uploadedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'photoId': photoId,
      'bookingId': bookingId,
      'providerId': providerId,
      'photoType': photoType,
      'photoUrl': photoUrl,
      'uploadedAt': uploadedAt?.toIso8601String(),
    };
  }
}
