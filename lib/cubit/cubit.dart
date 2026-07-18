import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:social_app/core/utils/app_logger.dart';
import 'package:social_app/cubit/states.dart';
import 'package:social_app/features/authentication/data/auth_repository.dart';
import 'package:social_app/features/chat/data/chat_repository.dart';
import 'package:social_app/features/posts/data/post_repository.dart';
import 'package:social_app/features/users/data/user_repository.dart';
import 'package:social_app/models/comment_model.dart';
import 'package:social_app/models/message_model.dart';
import 'package:social_app/models/post_model.dart';
import 'package:social_app/models/user_model.dart';
import 'package:social_app/modules/chats/chats_screen.dart';
import 'package:social_app/modules/feeds/feeds_screen.dart';
import 'package:social_app/modules/new_post/new_post_screen.dart';
import 'package:social_app/modules/settings/settings_screen.dart';
import 'package:social_app/modules/users/users_screen.dart';
import 'package:social_app/shared/constants.dart';

/// App-level cubit for the authenticated shell (feed, users, chat, profile,
/// theme, navigation).
///
/// All Firebase access is delegated to repositories; this cubit only holds
/// state and orchestrates calls. (Comment operations are the remaining
/// exception, pending verification of the comments screen queries.)
class SocialCubit extends Cubit<States> {
  SocialCubit({
    AuthRepository? authRepository,
    UserRepository? userRepository,
    PostRepository? postRepository,
    ChatRepository? chatRepository,
  })  : _authRepository = authRepository ?? AuthRepository(),
        _userRepository = userRepository ?? UserRepository(),
        _postRepository = postRepository ?? PostRepository(),
        _chatRepository = chatRepository ?? ChatRepository(),
        super(InitialState());

  final AuthRepository _authRepository;
  final UserRepository _userRepository;
  final PostRepository _postRepository;
  final ChatRepository _chatRepository;

  static SocialCubit get(context) => BlocProvider.of(context);

  // ---------------------------------------------------------------------------
  // Current user
  // ---------------------------------------------------------------------------
  UserModel? userModel;

  Future<void> getUserData() async {
    emit(GetUserLoadingState());
    try {
      userModel = await _userRepository.getUser(uId ?? '');
      emit(GetUserSuccessState());
    } catch (error) {
      AppLogger.error('getUserData failed', error: error);
      emit(GetUserErrorState(error.toString()));
    }
  }

  Future<void> emailVerified() async {
    if (!_authRepository.isEmailVerified) return;
    try {
      await _userRepository.markEmailVerified(uId ?? '');
      emit(EmailVerifySuccessState());
    } catch (error) {
      emit(EmailVerifyErrorState(error.toString()));
    }
  }

  // ---------------------------------------------------------------------------
  // Navigation & theme
  // ---------------------------------------------------------------------------
  int currentIndex = 0;
  List<Widget> screens = [
    const FeedsScreen(),
    ChatsScreen(),
    NewPostScreen(),
    const UsersScreen(),
    const SettingsScreen(),
  ];
  List titles = ["News Feed", "Chats", "Post", "Users", "Settings"];

  void changeBottomNavigation(int index) {
    if (index == 1) {
      getUsers();
    }
    if (index == 2) {
      emit(NewPostState());
    } else {
      currentIndex = index;
      emit(ChangeBottomNavState());
    }
  }

  bool isDarkMode = false;
  void changeThemeMode() {
    isDarkMode = !isDarkMode;
    emit(ChangeThemeModeState());
  }

  // ---------------------------------------------------------------------------
  // Profile / cover images
  // ---------------------------------------------------------------------------
  File? profileImage;
  ImagePicker picker = ImagePicker();

  Future<void> getProfileImage() async {
    emit(ProfileImagePickedLoadingState());
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    try {
      if (pickedFile != null) {
        profileImage = File(pickedFile.path);
        emit(ProfileImagePickedSuccessState());
      } else {
        AppLogger.debug('No profile image selected');
        emit(ProfileImageNotPickedSuccessState());
      }
    } catch (error) {
      emit(ProfileImagePickedErrorState(error.toString()));
    }
  }

  File? coverImage;
  Future<void> getCoverImage() async {
    emit(CoverImagePickedLoadingState());
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    try {
      if (pickedFile != null) {
        coverImage = File(pickedFile.path);
        emit(CoverImagePickedSuccessState());
      } else {
        AppLogger.debug('No cover image selected');
        emit(CoverImageNotPickedSuccessState());
      }
    } catch (error) {
      emit(CoverImagePickedErrorState(error.toString()));
    }
  }

  Future<void> uploadProfileImage({
    required String name,
    required String bio,
    required String phone,
  }) async {
    emit(ProfileImageUploadedLoadingState());
    try {
      final url = await _userRepository.uploadUserImage(profileImage!);
      await updateUserData(name: name, bio: bio, phone: phone, profile: url);
    } catch (error) {
      AppLogger.error('uploadProfileImage failed', error: error);
      emit(ProfileImageUploadedErrorState(error.toString()));
    }
  }

  Future<void> uploadCoverImage({
    required String name,
    required String bio,
    required String phone,
  }) async {
    emit(CoverImageUploadedLoadingState());
    try {
      final url = await _userRepository.uploadUserImage(coverImage!);
      await updateUserData(name: name, bio: bio, phone: phone, cover: url);
    } catch (error) {
      AppLogger.error('uploadCoverImage failed', error: error);
      emit(CoverImageUploadedErrorState(error.toString()));
    }
  }

  Future<void> updateUserData({
    required String name,
    required String bio,
    required String phone,
    String? profile,
    String? cover,
  }) async {
    final model = UserModel(
      uId: userModel?.uId,
      name: name,
      bio: bio,
      phone: phone,
      email: userModel?.email,
      isEmailVerified: userModel?.isEmailVerified,
      image: profile ?? userModel?.image,
      cover: cover ?? userModel?.cover,
    );
    try {
      await _userRepository.updateUser(model);
      await getUserData();
      clearProfileAndCoverImageVariables();
      emit(UpdateUserSuccessState());
    } catch (error) {
      emit(UpdateUserErrorState(error.toString()));
    }
  }

  void clearProfileAndCoverImageVariables() {
    profileImage = null;
    coverImage = null;
  }

  // ---------------------------------------------------------------------------
  // Posts
  // ---------------------------------------------------------------------------
  File? postImage;
  Future<void> getPostImage() async {
    emit(PostImagePickedLoadingState());
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      postImage = File(pickedFile.path);
      emit(PostImagePickedSuccessState());
    } else {
      AppLogger.debug('No post image selected');
      emit(PostImagePickedErrorState());
    }
  }

  Future<void> uploadPostImage({
    required String dateTime,
    required String text,
  }) async {
    emit(UploadPostImageLoadingState());
    try {
      final url = await _postRepository.uploadPostImage(postImage!);
      await createPost(dateTime: dateTime, text: text, postImage: url);
    } catch (error) {
      AppLogger.error('uploadPostImage failed', error: error);
      emit(UploadPostImageErrorState(error.toString()));
    }
  }

  void clearPostImage() {
    postImage = null;
    emit(ClearPostImageState());
  }

  Future<void> createPost({
    required String dateTime,
    required String text,
    String? postImage,
  }) async {
    emit(CreatePostLoadingState());
    final model = PostModel(
      uId: userModel?.uId,
      name: userModel?.name ?? "user",
      image: userModel?.image ?? "",
      dateTime: dateTime,
      text: text,
      postImage: postImage ?? "",
    );
    try {
      await _postRepository.createPost(model);
      emit(CreatePostSuccessState());
    } catch (error) {
      AppLogger.error('createPost failed', error: error);
      emit(CreatePostErrorState(error.toString()));
    }
  }

  /// Index-aligned parallel lists: `posts[i]` <-> `postsId[i]` <-> `likes[i]`.
  List<PostModel> posts = [];
  List<String> postsId = [];
  List<int> likes = [];

  Future<void> getPosts() async {
    emit(GetPostsLoadingState());
    try {
      final result = await _postRepository.fetchPosts();
      posts = [for (final item in result) item.post];
      postsId = [for (final item in result) item.id];
      likes = [for (final item in result) item.likeCount];
      emit(GetPostsSuccessState());
    } catch (error) {
      AppLogger.error('getPosts failed', error: error);
      emit(GetPostsErrorState(error.toString()));
    }
  }

  /// Toggles the current user's like on a post and updates the local count
  /// optimistically so the UI reflects the change without a full refetch.
  Future<void> postLike(String postId) async {
    try {
      final liked = await _postRepository.toggleLike(
        postId: postId,
        userId: userModel?.uId ?? '',
      );
      final index = postsId.indexOf(postId);
      if (index != -1) {
        if (liked) {
          likes[index] += 1;
        } else if (likes[index] > 0) {
          likes[index] -= 1;
        }
      }
      emit(PostLikeSuccessState());
    } catch (error) {
      AppLogger.error('postLike failed', error: error);
      emit(PostLikeErrorState(error.toString()));
    }
  }

  // ---------------------------------------------------------------------------
  // Comments (still using Firestore directly; extraction pending)
  // ---------------------------------------------------------------------------
  Future<void> createComment({
    required String comment,
    required String postId,
  }) async {
    emit(CreateCommentLoadingState());
    try {
      if (userModel == null) {
        emit(CreateCommentErrorState("User not logged in"));
        return;
      }
      if (comment.trim().isEmpty) {
        emit(CreateCommentErrorState("Comment cannot be empty"));
        return;
      }

      final commentRef = FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc();

      final model = CommentModel(
        commentId: commentRef.id,
        uId: userModel!.uId,
        name: userModel!.name ?? "User",
        image: userModel!.image ?? "",
        comment: comment.trim(),
        dateTime: DateTime.now().toIso8601String(),
      );

      await commentRef.set(model.toMap());
      emit(CreateCommentSuccessState());
    } catch (error) {
      AppLogger.error('createComment failed', error: error);
      emit(CreateCommentErrorState(error.toString()));
    }
  }

  Future<void> likeComment({
    required String postId,
    required String commentId,
  }) async {
    emit(CommentLikeLoadingState());
    try {
      final currentUserId = userModel!.uId!;
      final commentRef = FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc(commentId);

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(commentRef);
        if (!snapshot.exists) {
          throw Exception("Comment not found");
        }
        final data = snapshot.data() as Map<String, dynamic>;
        final likedBy = List<String>.from(data['likedBy'] ?? []);
        var currentLikes = (data['likes'] ?? 0) as int;

        if (likedBy.contains(currentUserId)) {
          likedBy.remove(currentUserId);
          currentLikes--;
        } else {
          likedBy.add(currentUserId);
          currentLikes++;
        }
        transaction.update(commentRef, {
          'likes': currentLikes,
          'likedBy': likedBy,
        });
      });

      emit(CommentLikeSuccessState());
    } catch (error) {
      emit(CommentLikeErrorState(error.toString()));
    }
  }

  Future<void> deleteComment({
    required String postId,
    required String commentId,
  }) async {
    emit(CommentDeleteLoadingState());
    try {
      await FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc(commentId)
          .delete();

      final replies = await FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .where('parentCommentId', isEqualTo: commentId)
          .get();

      for (final reply in replies.docs) {
        await reply.reference.delete();
      }

      emit(CommentDeleteSuccessState());
    } catch (error) {
      emit(CommentDeleteErrorState(error.toString()));
    }
  }

  Future<void> addReply({
    required String postId,
    required String comment,
    required String parentCommentId,
  }) async {
    emit(AddReplyLoadingState());
    try {
      if (userModel == null) {
        emit(AddReplyErrorState("User not logged in"));
        return;
      }

      final replyRef = FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc();

      final replyData = {
        'commentId': replyRef.id,
        'uId': userModel!.uId,
        'name': userModel!.name ?? "User",
        'image': userModel!.image ?? "",
        'comment': comment.trim(),
        'dateTime': DateTime.now().toIso8601String(),
        'likes': 0,
        'likedBy': [],
        'parentCommentId': parentCommentId,
      };

      await replyRef.set(replyData);
      emit(AddReplySuccessState());
    } catch (error) {
      AppLogger.error('addReply failed', error: error);
      emit(AddReplyErrorState(error.toString()));
    }
  }

  Stream<QuerySnapshot> getRepliesStream(String postId, String parentCommentId) {
    return FirebaseFirestore.instance
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .where('parentCommentId', isEqualTo: parentCommentId)
        .orderBy('dateTime', descending: false)
        .snapshots();
  }

  // ---------------------------------------------------------------------------
  // Users
  // ---------------------------------------------------------------------------
  List<UserModel> users = [];

  Future<void> getUsers() async {
    emit(GetAllUsersLoadingState());
    try {
      users = await _userRepository.getUsers(userModel?.uId);
      emit(GetAllUsersSuccessState());
    } catch (error) {
      AppLogger.error('getUsers failed', error: error);
      emit(GetAllUsersErrorState(error.toString()));
    }
  }

  // ---------------------------------------------------------------------------
  // Chat
  // ---------------------------------------------------------------------------
  Future<void> sendMessage({
    required String receiverId,
    required String dateTime,
    required String text,
  }) async {
    final message = MessageModel(
      text: text,
      receiverId: receiverId,
      senderId: userModel?.uId ?? "",
      dateTime: dateTime,
    );
    try {
      await _chatRepository.sendMessage(
        senderId: userModel?.uId ?? '',
        receiverId: receiverId,
        message: message,
      );
      emit(SendMessageSuccessState());
    } catch (error) {
      AppLogger.error('sendMessage failed', error: error);
      emit(SendMessageErrorState(error.toString()));
    }
  }

  List<MessageModel> messages = [];
  StreamSubscription<List<MessageModel>>? _messagesSubscription;

  /// Streams the conversation with [receiverId]. Any previous subscription is
  /// cancelled first to avoid leaking listeners.
  Future<void> getMessages({required String receiverId}) async {
    await _messagesSubscription?.cancel();
    messages = [];
    _messagesSubscription = _chatRepository
        .messages(userId: userModel?.uId ?? '', peerId: receiverId)
        .listen((event) {
      messages = event;
      emit(GetMessageSuccessState());
    }, onError: (Object error) {
      AppLogger.error('getMessages failed', error: error);
      emit(SendMessageErrorState(error.toString()));
    });
  }

  @override
  Future<void> close() {
    _messagesSubscription?.cancel();
    return super.close();
  }
}
