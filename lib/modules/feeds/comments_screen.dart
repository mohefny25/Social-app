// modules/feeds/comments_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/features/home/presentation/cubit/social_cubit.dart';
import 'package:social_app/features/home/presentation/cubit/social_states.dart';
import 'package:social_app/features/posts/data/models/comment_model.dart';
import 'package:social_app/core/widgets/components.dart';

class CommentsScreen extends StatelessWidget {
  final String postId;

   CommentsScreen({
    super.key,
    required this.postId,
  });

  final TextEditingController commentController = TextEditingController();
  final TextEditingController replyController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SocialCubit, States>(
      listener: (context, state) {
        // حالات النجاح
        if (state is CreateCommentSuccessState) {
          commentController.clear();
          showSnakBar(
            context: context,
            msg: "Comment added successfully!",
            color: Colors.green,
          );
        } else if (state is AddReplySuccessState) {
          replyController.clear();
          Navigator.pop(context);
          showSnakBar(
            context: context,
            msg: "Reply added successfully!",
            color: Colors.green,
          );
        } else if (state is CommentDeleteSuccessState) {
          showSnakBar(
            context: context,
            msg: "Comment deleted successfully!",
            color: Colors.green,
          );
        }
        // حالات الخطأ
        else if (state is CommentLikeErrorState) {
          showSnakBar(
            context: context,
            msg: "Error: ${state.error}",
            color: Colors.red,
          );
        } else if (state is CommentDeleteErrorState) {
          showSnakBar(
            context: context,
            msg: "Error: ${state.error}",
            color: Colors.red,
          );
        } else if (state is AddReplyErrorState) {
          showSnakBar(
            context: context,
            msg: "Error: ${state.error}",
            color: Colors.red,
          );
        } else if (state is CreateCommentErrorState) {
          showSnakBar(
            context: context,
            msg: "Error: ${state.error}",
            color: Colors.red,
          );
        }
      },
      builder: (context, state) {
        SocialCubit cubit = SocialCubit.get(context);

        return Scaffold(
          appBar: defaultAppBar(
            context: context,
            tittle: "Comments",
          ),
          body: Column(
            children: [
              // قائمة التعليقات
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('posts')
                      .doc(postId)
                      .collection('comments')
                      .where('parentCommentId', isNull: true)
                      .orderBy('dateTime', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text('Error: ${snapshot.error}'),
                      );
                    }

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.comment,
                              size: 80,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No comments yet',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Be the first to comment',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: snapshot.data!.docs.length,
                      itemBuilder: (context, index) {
                        var commentData = snapshot.data!.docs[index].data() as Map<String, dynamic>;
                        CommentModel comment = CommentModel.fromMap(commentData);

                        return buildCommentItem(
                          comment: comment,
                          cubit: cubit,
                          postId: postId,
                          replyController: replyController, context: context,
                        );
                      },
                    );
                  },
                ),
              ),

              // خط فاصل
              Container(
                height: 1,
                color: Colors.grey,
              ),
              const SizedBox(height: 3),

              // حقل إضافة تعليق جديد
              Padding(
                padding: const EdgeInsets.all(4.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: cubit.isDarkMode
                        ? Colors.grey[600]
                        : Colors.grey[300],
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundImage: NetworkImage(
                            cubit.userModel?.image ?? "",
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: commentController,
                            keyboardType: TextInputType.text,
                            decoration: InputDecoration(
                              hintText: "Comment as ${cubit.userModel?.name ?? 'user'}",
                              hintStyle: const TextStyle(fontSize: 14),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        if (state is CreateCommentLoadingState)
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        else
                          IconButton(
                            onPressed: () {
                              if (commentController.text.trim().isNotEmpty) {
                                cubit.createComment(
                                  comment: commentController.text.trim(),
                                  postId: postId,
                                );
                              } else {
                                showSnakBar(
                                  context: context,
                                  msg: "Please write a comment",
                                  color: Colors.orange,
                                );
                              }
                            },
                            icon: const Icon(Icons.send),
                            color: Colors.blue,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // بناء عنصر التعليق مع الردود
  Widget buildCommentItem({
    required CommentModel comment,
    required BuildContext context,
    required SocialCubit cubit,
    required String postId,
    required TextEditingController replyController,
  }) {
    bool isCurrentUser = cubit.userModel?.uId == comment.uId;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[100],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // صف التعليق الرئيسي
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // صورة المستخدم
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(comment.image ?? ""),
              ),
              const SizedBox(width: 8),

              // محتوى التعليق
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // صف الاسم والتاريخ
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            comment.name ?? "User",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatDate(comment.dateTime ?? ""),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // نص التعليق
                    Text(
                      comment.comment ?? "",
                      style: const TextStyle(fontSize: 14),
                    ),

                    const SizedBox(height: 8),

                    // أزرار التفاعل
                    Row(
                      children: [
                        // زر الإعجاب
                        StreamBuilder<DocumentSnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('posts')
                              .doc(postId)
                              .collection('comments')
                              .doc(comment.commentId)
                              .snapshots(),
                          builder: (context, snapshot) {
                            bool isLiked = false;
                            int likesCount = 0;

                            if (snapshot.hasData && snapshot.data!.exists) {
                              var data = snapshot.data!.data() as Map<String, dynamic>?;
                              if (data != null) {
                                likesCount = data['likes'] ?? 0;
                                List<String> likedBy = List<String>.from(data['likedBy'] ?? []);
                                isLiked = likedBy.contains(cubit.userModel?.uId);
                              }
                            }

                            return InkWell(
                              onTap: () {
                                if (comment.commentId != null) {
                                  cubit.likeComment(
                                    postId: postId,
                                    commentId: comment.commentId!,
                                  );
                                }
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    isLiked ? Icons.favorite : Icons.favorite_border,
                                    color: isLiked ? Colors.red : Colors.grey,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    "$likesCount",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isLiked ? Colors.red : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                        const SizedBox(width: 16),

                        // زر الرد
                        InkWell(
                          onTap: () {
                            if (comment.commentId != null) {
                              _showReplyDialog(
                                context: context,
                                cubit: cubit,
                                postId: postId,
                                parentCommentId: comment.commentId!,
                                replyController: replyController,
                                userName: comment.name ?? "User",
                              );
                            }
                          },
                          child: const Row(
                            children: [
                              Icon(
                                Icons.reply,
                                color: Colors.blue,
                                size: 16,
                              ),
                              SizedBox(width: 4),
                              Text(
                                "Reply",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),

                        // زر حذف
                        if (isCurrentUser && comment.commentId != null)
                          InkWell(
                            onTap: () {
                              _showDeleteDialog(
                                context: context,
                                cubit: cubit,
                                postId: postId,
                                commentId: comment.commentId!,
                              );
                            },
                            child: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                              size: 16,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          // عرض الردود - نسخة محسنة
          if (comment.commentId != null)
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('posts')
                  .doc(postId)
                  .collection('comments')
                  .where('parentCommentId', isEqualTo: comment.commentId)
                  .orderBy('dateTime', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                // حالة التحميل
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.only(left: 48, top: 8),
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }

                // حالة الخطأ
                if (snapshot.hasError) {
                  return const Padding(
                    padding: EdgeInsets.only(left: 48, top: 8),
                    child: Text(
                      'Error loading replies',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red,
                      ),
                    ),
                  );
                }

                // لا توجد ردود
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const SizedBox.shrink();
                }

                // عرض الردود
                return Padding(
                  padding: const EdgeInsets.only(left: 48, top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: snapshot.data!.docs.map((doc) {
                      var replyData = doc.data() as Map<String, dynamic>;
                      CommentModel reply = CommentModel.fromMap(replyData);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey[200],
                          border: Border.all(
                            color: Colors.grey[300]!,
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // صورة المستخدم للرد
                            CircleAvatar(
                              radius: 14,
                              backgroundImage: NetworkImage(reply.image ?? ""),
                            ),
                            const SizedBox(width: 8),

                            // محتوى الرد
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          reply.name ?? "User",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _formatDate(reply.dateTime ?? ""),
                                        style: const TextStyle(
                                          fontSize: 8,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    reply.comment ?? "",
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),

                            // إعجاب للردود
                            if (reply.commentId != null)
                              StreamBuilder<DocumentSnapshot>(
                                stream: FirebaseFirestore.instance
                                    .collection('posts')
                                    .doc(postId)
                                    .collection('comments')
                                    .doc(reply.commentId)
                                    .snapshots(),
                                builder: (context, replySnapshot) {
                                  bool isLiked = false;
                                  int likesCount = 0;

                                  if (replySnapshot.hasData && replySnapshot.data!.exists) {
                                    var data = replySnapshot.data!.data() as Map<String, dynamic>?;
                                    if (data != null) {
                                      likesCount = data['likes'] ?? 0;
                                      List<String> likedBy = List<String>.from(data['likedBy'] ?? []);
                                      isLiked = likedBy.contains(cubit.userModel?.uId);
                                    }
                                  }

                                  return InkWell(
                                    onTap: () {
                                      if (reply.commentId != null) {
                                        cubit.likeComment(
                                          postId: postId,
                                          commentId: reply.commentId!,
                                        );
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        color: isLiked
                                            ? Colors.red.withValues(alpha: 0.1)
                                            : Colors.transparent,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            isLiked ? Icons.favorite : Icons.favorite_border,
                                            color: isLiked ? Colors.red : Colors.grey,
                                            size: 12,
                                          ),
                                          const SizedBox(width: 2),
                                          Text(
                                            "$likesCount",
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: isLiked ? Colors.red : Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // حوار الرد على تعليق
  void _showReplyDialog({
    required BuildContext context,
    required SocialCubit cubit,
    required String postId,
    required String parentCommentId,
    required TextEditingController replyController,
    required String userName,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text("Reply to $userName"),
          content: TextField(
            controller: replyController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: "Write your reply...",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                replyController.clear();
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                if (replyController.text.trim().isNotEmpty) {
                  cubit.addReply(
                    postId: postId,
                    comment: replyController.text.trim(),
                    parentCommentId: parentCommentId,
                  );
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text("Reply"),
            ),
          ],
        );
      },
    );
  }

  // حوار تأكيد الحذف
  void _showDeleteDialog({
    required BuildContext context,
    required SocialCubit cubit,
    required String postId,
    required String commentId,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Delete Comment"),
          content: const Text("Are you sure you want to delete this comment?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                cubit.deleteComment(
                  postId: postId,
                  commentId: commentId,
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  // دالة تنسيق التاريخ
  String _formatDate(String dateTimeString) {
    try {
      DateTime dateTime = DateTime.parse(dateTimeString);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inDays > 0) {
        return '${difference.inDays}d';
      } else if (difference.inHours > 0) {
        return '${difference.inHours}h';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes}m';
      } else {
        return 'now';
      }
    } catch (e) {
      return '';
    }
  }
}