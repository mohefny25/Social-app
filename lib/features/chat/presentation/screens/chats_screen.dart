import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/features/chat/presentation/screens/chat_details_screen.dart';
import 'package:social_app/features/home/presentation/cubit/social_states.dart';
import 'package:social_app/features/users/data/models/user_model.dart';
import 'package:social_app/core/widgets/components.dart';
import 'package:social_app/core/widgets/conditional_builder.dart';

import 'package:social_app/features/home/presentation/cubit/social_cubit.dart';

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});


  @override
  Widget build(BuildContext context) {
    final cubit = SocialCubit.get(context);

    return BlocConsumer<SocialCubit, States>(
      listener: (context, state) {

        // TODO: implement listener
      },
      builder: (context, state) {
        return conditionalBuilder(
            context: context,
            condition: cubit.users.isNotEmpty,

          fallback:(context)=> const Center(child: CircularProgressIndicator()),
          builder: (BuildContext context)=>ListView.separated(
              physics: const BouncingScrollPhysics(),
              itemBuilder: (context, index) => buildChatItem(cubit.users[index],context),
              separatorBuilder: (context, index) => Container(height: 5,),
              itemCount: SocialCubit.get(context).users.length),
        );
      },
    );
  }

  Widget buildChatItem(UserModel model,context) =>
      InkWell(
        onTap: (){
          navigateTo(context , ChatDetailsScreen(
            userModel: model,
          ));
        },
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundImage: CachedNetworkImageProvider(model.image ??
                    "https://static.vecteezy.com/system/resources/thumbnails/035/460/806/small_2x/anime-cartoon-character-design-illustration-manually-created-vector.jpg"),
              ),
              const SizedBox(width: 10),
              Text(
                model.name ?? "user",
                style: const TextStyle(fontSize: 15),
              ),

            ],
          ),
        ),
      );
}
