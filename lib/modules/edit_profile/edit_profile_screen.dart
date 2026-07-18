import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/features/home/presentation/cubit/social_cubit.dart';
import 'package:social_app/features/home/presentation/cubit/social_states.dart';
import 'package:social_app/core/widgets/components.dart';
import 'package:social_app/core/widgets/custom_rectangular_progress_indicator.dart';

import 'package:social_app/core/widgets/custom_circular_progress_indicator.dart';


class EditProfileScreen extends StatelessWidget {
   EditProfileScreen({super.key});

   final TextEditingController nameController=TextEditingController();
   final TextEditingController bioController=TextEditingController();
   final TextEditingController phoneController=TextEditingController();

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.sizeOf(context).width;
    //double height = MediaQuery.sizeOf(context).height;
    return BlocConsumer<SocialCubit, States>(
  listener: (context, state) {
    if (state is UpdateUserSuccessState) {
      Navigator.pop(context);
    }


    // TODO: implement listener
  },
  builder: (context, state) {
    SocialCubit cubit=SocialCubit.get(context);
    var userModel=cubit.userModel;
    var profileImage=cubit.profileImage;
    var coverImage = cubit.coverImage;
    nameController.text=userModel?.name??"user";
    bioController.text=userModel?.bio??"";
    phoneController.text=userModel?.phone??"";
    return Scaffold(
      appBar: defaultAppBar(
          context: context,
          tittle: "Edit Profile",
          actions: [
            defaultTextButton(
                onPressed: ()  {


                    if (cubit.profileImage != null ) {
                       cubit.uploadProfileImage(
                         name: nameController.text,
                         bio: bioController.text,
                         phone: phoneController.text,
                       );
                    }
                    if (cubit.coverImage != null) {
                        cubit.uploadCoverImage(
                         name: nameController.text,
                         bio: bioController.text,
                         phone: phoneController.text,
                       );
                    }
                    if (cubit.coverImage == null && cubit.profileImage == null) {
                      cubit.updateUserData(
                      name: nameController.text,
                      bio: bioController.text,
                      phone: phoneController.text,
                    );
                    }
                   // Navigator.pop(context);




                },

                text: "Update"
            ),
            const SizedBox(width: 15,)
          ]
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              const SizedBox(height: 5,),
              SizedBox(
                height: 190,
                child: Stack(
                  children: [
                    Stack(
                      children: [
                        if(state is CoverImageUploadedLoadingState)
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
                                    borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(4),
                                        topRight: Radius.circular(4)),
                                    image: DecorationImage(

                                      image:coverImage ==null? CachedNetworkImageProvider(
                                          userModel?.cover??"https://www.systemcenterdudes.com/wp-content/themes/scd/assets/images/post-default.jpg")
                                      :FileImage(coverImage),
                                      fit:BoxFit.cover,
                                    )
                                ),

                              ),
                            ],
                          ),
                        ),
                        Align(
                            alignment: AlignmentDirectional.topEnd,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: CircleAvatar(
                                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        
                                child: IconButton(
                                    onPressed: (){
                                      cubit.getCoverImage()
                                      //     .then((value){
                                      //   cubit.uploadCoverImage();
                                      // }).catchError((error){
                                      //   if (kDebugMode) {
                                      //     print(error.toString());
                                      //   }
                                      // })
                                      ;
                                    },
                                    icon: const Icon(Icons.camera_alt_outlined)),
                              ),
                            ))
                      ],
                    ),
                    Align(
                      alignment: AlignmentDirectional.bottomCenter,
                      child: CircleAvatar(
        
                        radius: 63,
                        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                        child: Stack(
                          children: [
                            if(state is ProfileImageUploadedLoadingState)
                            const Center(
                              child: CustomCircleProgressIndicator(
                                shape: BoxShape.circle,
                                width: 130,
                                height: 130,),
                            ),
                            Center(
                              child: CircleAvatar(
        
                                radius: 60,
                                backgroundImage:profileImage ==null? CachedNetworkImageProvider(
                                    userModel?.image??"https://thumbs.dreamstime.com/b/default-avatar-profile-icon-vector-social-media-user-photo-concept-285140929.jpg")
                                    :FileImage(profileImage),
                              ),
                            ),
                            Align(
                                alignment: AlignmentDirectional.bottomEnd,
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: CircleAvatar(
                                    radius: 20,
                                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        
                                    child: IconButton(
                                        onPressed: (){
                                          cubit.getProfileImage()
                                          //     .then((value){
                                          //   cubit.uploadProfileImage();
                                          // }).catchError((error){
                                          //   if (kDebugMode) {
                                          //     print(error.toString());
                                          //
                                          //   }})
                                          ;
                                        },
                                        icon: const Icon(Icons.camera_alt_outlined)),
                                  ),
                                ))
                          ],
                        ),
        
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 5,),
              //IF want 2 buttons for profile Image and cover image
              if(cubit.profileImage != null || cubit.coverImage!=null)
              Column(
                children: [
                  Row(

                    children: [

                      SizedBox(width: width*0.05,),
                      if(cubit.profileImage != null)
                      Expanded(child: Column(
                        children: [
                          defaultButton(
                              function: (){
                                cubit.uploadProfileImage(
                              name: nameController.text,
                                    bio: bioController.text,
                                    phone: phoneController.text,);
                              },
                              text: "Update profile",
                          isBorderRadius: true),
                          if(state is ProfileImageUploadedLoadingState)
                          const LinearProgressIndicator()
                        ],
                      )),
                      if(cubit.profileImage != null && cubit.coverImage!=null)
                      SizedBox(width: width*0.05,),
                      if(cubit.coverImage != null)
                      Expanded(child: Column(
                        children: [
                          defaultButton(
                              function: (){
                                cubit.uploadCoverImage(
                                name: nameController.text,
                                    bio: bioController.text,
                                    phone: phoneController.text,);
                              },
                              text: "Update cover",
                              isBorderRadius: true),
                          if(state is CoverImageUploadedLoadingState)
                          const LinearProgressIndicator()
                        ],
                      )),
                      SizedBox(width: width*0.05,),

                    ],
                  ),

                  const SizedBox(height: 10,),
                ],
              ),
              defaultFormField(
                  controller: nameController,
                  type: TextInputType.text,
                  validate: (value){
                    if(value.isEmpty){
                      return "name must not be empty";
                    }return null;
                  },
                  label: "Name",
                  prefix: Icons.person),
              const SizedBox(height: 10,),
              defaultFormField(
                  controller: bioController,
                  type: TextInputType.text,
                  validate: (value){
        
                  },
                  label: "Bio",
                  prefix: Icons.description),
              const SizedBox(height: 10,),
              defaultFormField(
                  controller: phoneController,
                  type: TextInputType.text,
                  validate: (value){
                    if(value.isEmpty){
                      return "Phone must not be empty";
                    }return null;
                  },
                  label: "Phone",
                  prefix: Icons.phone),

            ],
          ),
        ),
      ),

    );
  },
);
  }
}
