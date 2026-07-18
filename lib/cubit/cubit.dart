
import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:social_app/core/utils/app_logger.dart';
import 'package:social_app/cubit/states.dart';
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
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;

class SocialCubit extends Cubit<States>{
  SocialCubit():super(InitialState());

  static SocialCubit get(context)=>BlocProvider.of(context);

  UserModel? userModel;
  void getUserData(){
    emit(GetUserLoadingState());
    FirebaseFirestore.instance
        .collection("user")
        .doc(uId).get().then((value){
      if(value.data()!=null) {
        userModel = UserModel.fromJson(value.data()??{"":""});
      }
      emit(GetUserSuccessState());
    }).catchError((error){
      AppLogger.error('getUserData failed', error: error);
      emit(GetUserErrorState(error.toString()));
    });
  }
void emailVerified(){

    if(FirebaseAuth.instance.currentUser?.emailVerified??false){
      FirebaseFirestore.instance
          .collection('user')
          .doc(uId)
          .update({'isEmailVerified':true})
          .then((value){
            emit(EmailVerifySuccessState());
      })
          .catchError((error){
        if (error is FirebaseException) {
          emit(EmailVerifyErrorState(error.message ?? error.code));
        } else {
          emit(EmailVerifyErrorState(error.toString()));
        }

      });
    }
}
int currentIndex=0;
   List<Widget> screens=[
     const FeedsScreen(),
     ChatsScreen(),
     NewPostScreen(),
     const UsersScreen(),
     const SettingsScreen()
   ];
   List titles=[
     "News Feed",
     "Chats",
     "Post",
     "Users",
     "Settings"
   ];
void changeBottomNavigation(int index){
  if(index==1 ) {
    users.clear();
    getUsers();
  }

  if(index==2){
    emit(NewPostState());
  }else{
    currentIndex = index;
    emit(ChangeBottomNavState());
  }

}
 bool isDarkMode=false;
void changeThemeMode(){
  isDarkMode=!isDarkMode;
  emit(ChangeThemeModeState());
}
  File? profileImage;
  ImagePicker  picker =ImagePicker();

  Future<void> getProfileImage()async{
      emit(ProfileImagePickedLoadingState());
    final pickedFile = await picker.pickImage(
        source: ImageSource.gallery);
    try{
    if(pickedFile != null){
      profileImage = File(pickedFile.path);
      emit(ProfileImagePickedSuccessState());
    }else{
      AppLogger.debug('No profile image selected');
      emit(ProfileImageNotPickedSuccessState());
    }}catch(error){
      emit(ProfileImagePickedErrorState(error.toString()));
    }


  }
  File? coverImage;
  Future<void> getCoverImage()async{
    emit(CoverImagePickedLoadingState());
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    try{
      if (pickedFile != null) {
        coverImage = File(pickedFile.path);
        emit(CoverImagePickedSuccessState());
      }else{
        AppLogger.debug('No cover image selected');
        emit(CoverImageNotPickedSuccessState());
      }
    }catch(error){
      emit(CoverImagePickedErrorState(error.toString()));

    }

  }

  Future<void> uploadProfileImage({
    required String name,
    required String bio,
    required String phone,})  async {
    emit(ProfileImageUploadedLoadingState());
        await firebase_storage.FirebaseStorage.instance
          .ref()
          .child("user/${Uri.file(profileImage!.path).pathSegments.last}")
          .putFile(profileImage!).then((value){
            value.ref.getDownloadURL().then((value){
              updateUserData(name: name, bio: bio, phone: phone,profile: value);
            }).catchError((error){
              emit(ProfileImageUploadedErrorState(error.toString()));
              AppLogger.error('uploadProfileImage: download URL failed', error: error);
            });
       }).catchError((error){
         emit(ProfileImageUploadedErrorState(error.toString()));
         AppLogger.error('uploadProfileImage failed', error: error);
       });
  }
  
  Future<void> uploadCoverImage({
    required String name,
    required String bio,
    required String phone,})  async {
    emit(CoverImageUploadedLoadingState());


          await firebase_storage.FirebaseStorage.instance
          .ref()
          .child('user/${Uri.file(coverImage!.path).pathSegments.last}')
          .putFile(coverImage!).then((value){
            value.ref.getDownloadURL().then((value){
              updateUserData(name: name, bio: bio, phone: phone,cover: value);
            }).catchError((error){
              emit(CoverImageUploadedErrorState(error.toString()));
              AppLogger.error('uploadCoverImage: download URL failed', error: error);
            });
      }).catchError((error){
        emit(CoverImageUploadedErrorState(error.toString()));
        AppLogger.error('uploadCoverImage failed', error: error);
      });
  }
  Future<void> updateUserData({
    required String name,
    required String bio,
    required String phone,
    String? profile,
    String? cover

  })async{
    UserModel model = UserModel(
        uId: userModel?.uId,
        name: name,
        bio: bio,
        phone: phone,
        email: userModel?.email,
        isEmailVerified: userModel?.isEmailVerified,
        image: profile??userModel?.image,
        cover: cover??userModel?.cover
    );

    await FirebaseFirestore.instance
        .collection('user')
        .doc(userModel?.uId)
        .update(model.toMap())
        .then((value) {
      getUserData();
      clearProfileAndCoverImageVariables();
      emit(UpdateUserSuccessState());
    }).catchError((error) {
      if (error is FirebaseException) {
        emit(UpdateUserErrorState(error.message ?? error.code));
      } else {
        emit(UpdateUserErrorState(error.toString()));
      }
    });
  }

  void clearProfileAndCoverImageVariables() {
    profileImage = null;
    coverImage = null;

  }
  File? postImage;
  Future<void> getPostImage()async{
    emit(PostImagePickedLoadingState());
    final pickedFile =
    await picker.pickImage(source: ImageSource.gallery);
    if(pickedFile!=null){
      postImage = File(pickedFile.path);
      emit(PostImagePickedSuccessState());
    }else{
      AppLogger.debug('No post image selected');
      emit(PostImagePickedErrorState());
    }
  }

  Future<void> uploadPostImage({
    required String dateTime,
    required String text,

})async{
    emit(UploadPostImageLoadingState());
    await firebase_storage.FirebaseStorage.instance
    .ref()
    .child('posts/${Uri.file(postImage!.path).pathSegments.last}')
    .putFile(postImage!)
    .then((value){
      value.ref.getDownloadURL().then((value){
        createPost(dateTime: dateTime, text: text,postImage: value);
      }).catchError((error){
        AppLogger.error('uploadPostImage: download URL failed', error: error);
        emit(UploadPostImageErrorState(error.toString()));
      });
    }).catchError((error){
      AppLogger.error('uploadPostImage: upload failed', error: error);
      emit(UploadPostImageErrorState(error.toString()));
    });

}

  void clearPostImage(){
    postImage=null;
    emit(ClearPostImageState());
  }
  PostModel? postModel;
  Future<void> createPost({
    required String dateTime,
    required String text,
    String? postImage

  })async{
    emit(CreatePostLoadingState());
    PostModel model = PostModel(
      uId:userModel?.uId,
      name: userModel?.name??"user",
      image: userModel?.image??"",
      dateTime: dateTime,
      text: text,
      postImage: postImage??""
    );
    await FirebaseFirestore.instance
        .collection('posts')
        .add(model.toMap()).then((value){
      emit(CreatePostSuccessState());
    }).catchError((error){
      emit(CreatePostErrorState(error.toString()));
      AppLogger.error('createPost failed', error: error);
    });
  }

  List<PostModel> posts = [];
  List<String> postsId = [];
  List<int> likes = [];

  /// Loads all posts (oldest first) together with each post's like count.
  ///
  /// The three parallel lists ([posts], [postsId], [likes]) are rebuilt from
  /// scratch and stay index-aligned: `posts[i]` corresponds to `postsId[i]`
  /// and `likes[i]`. Like counts are fetched with [Future.wait], which
  /// preserves order, so there is no index race.
  Future<void> getPosts() async {
    emit(GetPostsLoadingState());
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('posts')
          .orderBy('dateTime')
          .get();

      final likeSnapshots = await Future.wait(
        snapshot.docs.map((doc) => doc.reference.collection('likes').get()),
      );

      posts = [
        for (final doc in snapshot.docs) PostModel.fromJson(doc.data()),
      ];
      postsId = [for (final doc in snapshot.docs) doc.id];
      likes = [for (final likeSnap in likeSnapshots) likeSnap.docs.length];

      emit(GetPostsSuccessState());
    } catch (error) {
      AppLogger.error('getPosts failed', error: error);
      emit(GetPostsErrorState(error.toString()));
    }
  }

  /// Toggles the current user's like on a post and updates the local count
  /// optimistically so the UI reflects the change without a full refetch.
  Future<void> postLike(String postId) async {
    final likeRef = FirebaseFirestore.instance
        .collection('posts')
        .doc(postId)
        .collection('likes')
        .doc(userModel?.uId);
    try {
      final existing = await likeRef.get();
      final index = postsId.indexOf(postId);
      if (existing.exists) {
        await likeRef.delete();
        if (index != -1 && likes[index] > 0) likes[index] -= 1;
      } else {
        await likeRef.set({'like': true});
        if (index != -1) likes[index] += 1;
      }
      emit(PostLikeSuccessState());
    } catch (error) {
      AppLogger.error('postLike failed', error: error);
      emit(PostLikeErrorState(error.toString()));
    }
  }

  Future<void> createComment({
    required String comment,
    required String postId,
  }) async {
    emit(CreateCommentLoadingState());

    try {
      // التحقق من وجود userModel
      if (userModel == null) {
        emit(CreateCommentErrorState("User not logged in"));
        return;
      }

      // التحقق من أن comment ليس فارغاً
      if (comment.trim().isEmpty) {
        emit(CreateCommentErrorState("Comment cannot be empty"));
        return;
      }

      // 1. إنشاء Document Reference جديد
      DocumentReference commentRef = FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc();

      // 2. إنشاء نموذج التعليق الكامل
      CommentModel model = CommentModel(
        commentId: commentRef.id,
        uId: userModel!.uId,
        name: userModel!.name ?? "مستخدم",
        image: userModel!.image ?? "",
        comment: comment.trim(),
        dateTime: DateTime.now().toIso8601String(), // تنسيق أفضل للتاريخ
      );

      // 3. حفظ جميع البيانات
      await commentRef.set(model.toMap());

      emit(CreateCommentSuccessState());

    } catch (error) {
      AppLogger.error('createComment failed', error: error);
      emit(CreateCommentErrorState(error.toString()));
    }
  }
  // في cubit/social_cubit.dart - أضف هذه الدوال

// إعجاب بتعليق
  Future<void> likeComment({
    required String postId,
    required String commentId,
  }) async {
    emit(CommentLikeLoadingState());

    try {
      String currentUserId = userModel!.uId!;

      DocumentReference commentRef = FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc(commentId);

      // استخدام Transaction للتأكد من عدم وجود تعارضات
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(commentRef);

        if (!snapshot.exists) {
          throw Exception("Comment not found");
        }

        Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
        List<String> likedBy = List<String>.from(data['likedBy'] ?? []);
        int currentLikes = data['likes'] ?? 0;

        if (likedBy.contains(currentUserId)) {
          // إزالة الإعجاب
          likedBy.remove(currentUserId);
          currentLikes--;
        } else {
          // إضافة إعجاب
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

// حذف تعليق
  Future<void> deleteComment({
    required String postId,
    required String commentId,
  }) async {
    emit(CommentDeleteLoadingState());

    try {
      // حذف التعليق
      await FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc(commentId)
          .delete();

      // حذف جميع الردود على هذا التعليق
      QuerySnapshot replies = await FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .where('parentCommentId', isEqualTo: commentId)
          .get();

      for (var reply in replies.docs) {
        await reply.reference.delete();
      }

      emit(CommentDeleteSuccessState());
    } catch (error) {
      emit(CommentDeleteErrorState(error.toString()));
    }
  }

// إضافة رد على تعليق
  // في cubit/social_cubit.dart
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

      DocumentReference replyRef = FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc();

      Map<String, dynamic> replyData = {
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

// جلب الردود على تعليق
  Stream<QuerySnapshot> getRepliesStream(String postId, String parentCommentId) {
    return FirebaseFirestore.instance
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .where('parentCommentId', isEqualTo: parentCommentId)
        .orderBy('dateTime', descending: false) // الأقدم أولاً
        .snapshots();
  }
  List<UserModel>users=[];

  /// Loads every user except the current one. Rebuilds [users] from scratch
  /// so repeated calls never accumulate duplicates.
  Future<void>getUsers()async{
    emit(GetAllUsersLoadingState());
    await FirebaseFirestore.instance
        .collection('user')
        .get().then((value){
          users = [
            for (final element in value.docs)
              if (element.data()['uId'] != userModel?.uId)
                UserModel.fromJson(element.data()),
          ];
          emit(GetAllUsersSuccessState());
    }).catchError((error){
      AppLogger.error('getUsers failed', error: error);
      emit(GetAllUsersErrorState(error.toString()));
    });
  }

  void sendMessage(
  {
    required String receiverId,
    required String dateTime,
    required String text
} ){
    MessageModel messageModel =MessageModel(
      text: text,
      receiverId: receiverId,
      senderId: userModel?.uId??"",
      dateTime: dateTime
    );
    //set my chat
     FirebaseFirestore.instance
    .collection('user')
    .doc(userModel?.uId)
    .collection('chats')
    .doc(receiverId)
    .collection('messages')
    .add(messageModel.toMap()).then((value){
      emit(SendMessageSuccessState());
    }).catchError((error){
      AppLogger.error('sendMessage (sender) failed', error: error);
      emit(SendMessageErrorState(error.toString()));
    });
    //set receiver chat
     FirebaseFirestore.instance
        .collection('user')
        .doc(receiverId)
        .collection('chats')
        .doc(userModel?.uId)
        .collection('messages')
        .add(messageModel.toMap()).then((value){
      emit(SendMessageSuccessState());
    }).catchError((error){
      AppLogger.error('sendMessage (receiver) failed', error: error);
      emit(SendMessageErrorState(error.toString()));
    });
  }

  List<MessageModel> messages=[];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _messagesSubscription;

  /// Streams the conversation with [receiverId]. The list is rebuilt on every
  /// snapshot (not appended) so messages never duplicate, and any previous
  /// subscription is cancelled first to avoid leaking listeners.
  Future<void> getMessages({required String receiverId}) async {
    await _messagesSubscription?.cancel();
    messages = [];
    _messagesSubscription = FirebaseFirestore.instance
        .collection('user')
        .doc(userModel?.uId)
        .collection('chats')
        .doc(receiverId)
        .collection('messages')
        .orderBy('dateTime')
        .snapshots()
        .listen((event) {
      messages = [
        for (final element in event.docs)
          MessageModel.fromJson(element.data()),
      ];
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