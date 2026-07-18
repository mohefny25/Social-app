
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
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

  Future<void> updatePostData({
    required String dateTime,
    required String text,
    String? postImage
  })async{
    emit(UpdatePostDataLoadingState());
    PostModel model =PostModel();
    await FirebaseFirestore.instance
    .collection('posts')
    .doc(uId)
    .update(model.toMap());



  }
  List<PostModel> posts = [];

  List<String> postsId = [];
  List<int> likes = [];
  void getPosts(){
    emit(GetPostsLoadingState());
    List<PostModel> reversePosts = posts.reversed.toList();
    FirebaseFirestore.instance
        .collection('posts')
        .get()
        .then((value){
          for (var element in value.docs) {
            element.reference
            .collection('likes')
            .get()
            .then((value){
              likes.add(value.docs.length);
              postsId.add(element.id);
              posts.add(PostModel.fromJson(element.data()));
              emit(GetPostsSuccessState());
            })
            .catchError((error){});

          }

    })
        .catchError((error){
          emit(GetPostsErrorState(error.toString()));
    });

  }
  void postLike(String postID){
    FirebaseFirestore.instance
        .collection('posts')
        .doc(postID)
        .collection('likes').doc(userModel?.uId)
        .set({'like': true}).then((value){
          emit(PostLikeSuccessState());
    }).catchError((error){
      emit(PostLikeErrorState(error.toString()));
    });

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
  Future<void>getUsers()async{
    emit(GetAllUsersLoadingState());
    await FirebaseFirestore.instance
        .collection('user')
        .get().then((value){
          for (var element in value.docs) {
            if(element.data()['uId']!=userModel?.uId) {
              users.add(UserModel.fromJson(element.data()));
            }
          }
          emit(GetAllUsersSuccessState());
    }).catchError((error){
      emit(GetPostsErrorState(error));
    });
  }

  void sendMessage(
  {
    required String receiverId,
    required String dateTime,
    required String text
} ){
    messages.clear();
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
      emit(SendMessageErrorState(error));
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
      emit(SendMessageErrorState(error));
    });



  }
  List<MessageModel> messages=[];
  Future<void>getMessages({
    required String receiverId
})async{
    FirebaseFirestore.instance
        .collection('user')
        .doc(userModel?.uId)
        .collection('chats')
        .doc(receiverId)
        .collection('messages')
        .orderBy('dateTime')
        .snapshots()
        .listen((event){
          for (var element in event.docs) {
            messages.add(MessageModel.fromJson(element.data()));
          }
          emit(GetMessageSuccessState());

    });

  }
  void firebaseMessaging(BuildContext context){

    FirebaseMessaging.onMessage.listen((RemoteMessage msg){
      showDialog(context: context, builder: (context)=>AlertDialog(
        title: Text(msg.notification?.title ??"N/A"),
        content: Text(msg.notification?.title ?? "N?A"),

      ));
    });
  }

  

}