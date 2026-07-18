// models/comment_model.dart
class CommentModel {
  final String? commentId;
  final String? comment;
  final String? uId;
  final String? name;
  final String? image;
  final String? dateTime;
  final int? likes; // عدد الإعجابات
  final List<String>? likedBy; // قائمة IDs المستخدمين الذين أعجبهم التعليق
  final String? parentCommentId; // للرد على تعليقات (null إذا كان تعليق أصلي)

  CommentModel({
    this.commentId,
    this.comment,
    this.uId,
    this.name,
    this.image,
    this.dateTime,
    this.likes,
    this.likedBy,
    this.parentCommentId, // null للتعليقات الأصلية، له قيمة للردود
  });

  Map<String, dynamic> toMap() {
    return {
      'commentId': commentId,
      'comment': comment,
      'uId': uId,
      'name': name,
      'image': image,
      'dateTime': dateTime,
      'likes': likes ?? 0,
      'likedBy': likedBy ?? [],
      'parentCommentId': parentCommentId,
    };
  }

  factory CommentModel.fromMap(Map<String, dynamic> map) {
    try {
      return CommentModel(
        commentId: map['commentId']?.toString(),
        comment: map['comment']?.toString(),
        uId: map['uId']?.toString(),
        name: map['name']?.toString(),
        image: map['image']?.toString(),
        dateTime: map['dateTime']?.toString(),
        likes: map['likes'] as int? ?? 0,
        likedBy: (map['likedBy'] as List?)?.cast<String>() ?? [],
        parentCommentId: map['parentCommentId']?.toString(),
      );
    } catch (e) {
      throw FormatException('Failed to parse CommentModel from map: $e');
    }
  }
}