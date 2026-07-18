import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/features/home/presentation/cubit/social_cubit.dart';
import 'package:social_app/features/posts/presentation/screens/feeds_screen.dart';
import 'package:social_app/core/widgets/components.dart';

import 'package:social_app/features/home/presentation/cubit/social_states.dart';
import 'package:social_app/core/widgets/custom_rectangular_progress_indicator.dart';

class NewPostScreen extends StatelessWidget {
   NewPostScreen({super.key});
   TextEditingController textController =TextEditingController();
   var dateTime =DateTime.now();


  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SocialCubit, States>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        SocialCubit cubit =SocialCubit.get(context);
        var postImage = cubit.postImage;
        return Scaffold(
          appBar: defaultAppBar(
              context: context,
              tittle: "Create Post",
            actions: [
              defaultTextButton(onPressed: (){
               if(cubit.postImage==null){
                 cubit.createPost(dateTime: dateTime.toString(),
                     text: textController.text).then((value){
                       cubit.getPosts();
                       navigateToAndReplace(context,
                           const FeedsScreen());
                 }).catchError((error){
                   if (kDebugMode) {
                     print(error.toString());
                   }
                 });
               }else{
                 cubit.uploadPostImage(
                     dateTime: dateTime.toString(),
                     text: textController.text).then((value){
                   cubit.getPosts();
                   navigateToAndReplace(context,
                       const FeedsScreen());
                 }).catchError((error){
                   if (kDebugMode) {
                   print(error.toString());
                 }
                 });
               }
              }, text: "POST")
            ]
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),

            child: Column(
              children: [
                if(state is CreatePostLoadingState || state is UploadPostImageLoadingState)
                const LinearProgressIndicator(),
                const SizedBox(height: 5,),
                const Row(
                  children: [
                    CircleAvatar(
                      radius: 25,
                      backgroundImage: NetworkImage(
                          "https://image.lexica.art/full_jpg/7515495b-982d-44d2-9931-5a8bbbf27532"),
                    ),
                    SizedBox(width: 10,),
                    Expanded(
                      child: Text(
                        "Mohammed Khaled", style: TextStyle(fontSize: 15),),
                    ),
                  ],
                ),
                Expanded(
                  child: defaultFormField(
                    controller: textController,
                      type: TextInputType.text,
                      hintText: "What is on your mind",
                      border: InputBorder.none,
                    isPrefix: false
                  ),
                ),
                if(cubit.postImage != null)
                Stack(
                  children: [
                    if(state is PostImagePickedLoadingState)
                      const CustomRectangularProgressIndicator(
                        width: double.infinity,
                        height: 144,),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.0),
                      child: Column(

                        children: [
                          const SizedBox(height: 2,),
                          Container(
                            height: 140,
                            width: double.infinity,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                image: DecorationImage(

                                  image:FileImage(postImage!),
                                  fit:BoxFit.cover,
                                )
                            ),

                          ),
                        ],
                      ),
                    ),
                    Align(
                        alignment: AlignmentDirectional.topEnd,
                        child: IconButton(
                            onPressed: (){
                              cubit.clearPostImage();
                            },
                            icon: Icon(Icons.close,
                          color: Theme.of(context).scaffoldBackgroundColor,)))
                  ],
                ),
                const SizedBox(height: 20,),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                          onPressed: (){
                            cubit.getPostImage();
                          },
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image),
                              SizedBox(width: 5,),
                              Text("add photo")

                            ],
                          )),
                    ),
                    const Expanded(
                        child: Center(child: Text("# Tags",style: TextStyle(color: Colors.green),)))
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
