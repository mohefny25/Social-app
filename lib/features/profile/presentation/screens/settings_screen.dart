import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/features/home/presentation/cubit/social_cubit.dart';
import 'package:social_app/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:social_app/core/widgets/components.dart';

import 'package:social_app/features/home/presentation/cubit/social_states.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return  BlocConsumer<SocialCubit, States>(
  listener: (context, state) {
    // TODO: implement listener
  },
  builder: (context, state) {
    SocialCubit cubit =SocialCubit.get(context);
    var userModel =cubit.userModel;
    return SingleChildScrollView(

      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            SizedBox(
              height: 190,
              child: Stack(
                children: [
                  Container(
      
                    height: 140,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4)),
                      image: DecorationImage(
      
                          image: CachedNetworkImageProvider(
                              userModel?.cover??"https://www.systemcenterdudes.com/wp-content/themes/scd/assets/images/post-default.jpg"),
                          fit:BoxFit.cover,
                      )
                    ),
                   ),
                  Align(
                    alignment: AlignmentDirectional.bottomCenter,
                    child: CircleAvatar(
      
                      radius: 63,
                      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                      child: CircleAvatar(
      
                        radius: 60,
                        backgroundImage: CachedNetworkImageProvider(
                            userModel?.image??"https://thumbs.dreamstime.com/b/default-avatar-profile-icon-vector-social-media-user-photo-concept-285140929.jpg"),
                      ),
      
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5,),
            Text(userModel?.name??"user",
              style: Theme.of(context).textTheme.bodyMedium,),
            Text(userModel?.bio??"bio ...",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      child: const Column(
                        children: [
                          Text("100"),
                          Text("Posts")
                        ],
                      ),
                      onTap: (){},
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      child: const Column(
                        children: [
                          Text("224"),
                          Text("Photos")
                        ],
                      ),
                      onTap: (){},
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      child: const Column(
                        children: [
                          Text("100K"),
                          Text("Followers")
                        ],
                      ),
                      onTap: (){},
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      child: const Column(
                        children: [
                          Text("100"),
                          Text("Following")
                        ],
                      ),
                      onTap: (){},
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(2)
                      )
                    ),
                      onPressed: (){},
                      child: const Text("Add Photos")),
                ),
                const SizedBox(width: 5,),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2)
                    )
                  ),
      
                    onPressed: () { 
                    navigateTo(context, EditProfileScreen());
                    },
                child: const Icon(Icons.edit))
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
