abstract class States {}
class InitialState  extends States{}
class GetUserLoadingState extends States{}
class GetUserSuccessState extends States{}
class GetUserErrorState extends States{
  final String error;
  GetUserErrorState(this.error);
}
class GetAllUsersLoadingState extends States{}
class GetAllUsersSuccessState extends States{}
class GetAllUsersErrorState extends States{
  final String error;
  GetAllUsersErrorState(this.error);
}

class EmailVerifySuccessState extends States{}
class EmailVerifyErrorState extends States{
  final String error;
  EmailVerifyErrorState(this.error);
}
class ChangeBottomNavState extends States{}
class NewPostState extends States{}
class ChangeThemeModeState extends States{}
class ProfileImagePickedLoadingState extends States{
}
class ProfileImagePickedSuccessState extends States{
}
class ProfileImageNotPickedSuccessState extends States{
}
class ProfileImagePickedErrorState extends States{
  final String error;
  ProfileImagePickedErrorState(this.error);
}
class CoverImagePickedLoadingState extends States{
}
class CoverImagePickedSuccessState extends States{
}
class CoverImageNotPickedSuccessState extends States{
}
class CoverImagePickedErrorState extends States{
  final String error;
  CoverImagePickedErrorState(this.error);
}
class ProfileImageUploadedLoadingState extends States{}
class ProfileImageUploadedSuccessState extends States{}
class ProfileImageUploadedErrorState extends States{
  final String error;
  ProfileImageUploadedErrorState(this.error);
}
class CoverImageUploadedLoadingState extends States{}
class CoverImageUploadedSuccessState extends States{}
class CoverImageUploadedErrorState extends States{
  final String error;
  CoverImageUploadedErrorState(this.error);
}
class UpdateUserLoadingState extends States{}
class UpdateUserSuccessState extends States{}
class UpdateUserErrorState extends States{
  final String error;
  UpdateUserErrorState(this.error);
}
class ProfileImageUrlSetState extends States{}
class CoverImageUrlSetState extends States{}
class CreatePostLoadingState extends States{}
class CreatePostSuccessState extends States{}
class CreatePostErrorState extends States{
  final String error;
  CreatePostErrorState(this.error);
}
class PostImagePickedLoadingState extends States{}
class PostImagePickedSuccessState extends States{}
class PostImagePickedErrorState extends States{

}
class UploadPostImageLoadingState extends States{}
class UploadPostImageErrorState extends States{
  final String error;
  UploadPostImageErrorState(this.error);
}
class UpdatePostDataLoadingState extends States{}
class UpdatePostDataSuccessState extends States{}
class UpdatePostDataErrorState extends States{
}
class ClearPostImageState extends States{}
class GetPostsLoadingState extends States{}
class GetPostsSuccessState extends States{}
class GetPostsErrorState extends States{
  final String error;
  GetPostsErrorState(this.error);
}
class PostLikeSuccessState extends States{}
class PostLikeErrorState extends States{
  final String error;
  PostLikeErrorState(this.error);
}
class CreateCommentLoadingState extends States{}
class CreateCommentSuccessState extends States{}
class CreateCommentErrorState extends States{
  final String error;
  CreateCommentErrorState(this.error);
}
// حالات التعليقات
class GetCommentsLoadingState extends States {}

class GetCommentsSuccessState extends States {}

class GetCommentsErrorState extends States {
  final String error;
  GetCommentsErrorState(this.error);
}

// في cubit/states.dart - أضف هذه الحالات

class CommentLikeLoadingState extends States {}
class CommentLikeSuccessState extends States {}
class CommentLikeErrorState extends States {
  final String error;
  CommentLikeErrorState(this.error);
}

// حالات حذف التعليقات
class CommentDeleteLoadingState extends States {}
class CommentDeleteSuccessState extends States {}
class CommentDeleteErrorState extends States {
  final String error;
  CommentDeleteErrorState(this.error);
}

// حالات إضافة ردود
class AddReplyLoadingState extends States {}
class AddReplySuccessState extends States {}
class AddReplyErrorState extends States {
  final String error;
  AddReplyErrorState(this.error);
}
class SendMessageSuccessState extends States{}
class SendMessageErrorState extends States{
  final String error;
  SendMessageErrorState(this.error);
}
class GetMessageSuccessState extends States{}


