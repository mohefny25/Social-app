import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/cubit/cubit.dart';
import 'package:social_app/cubit/states.dart';
import 'package:social_app/models/post_model.dart';
import 'package:social_app/modules/feeds/comments_screen.dart';
import 'package:social_app/shared/components.dart';
import 'package:social_app/shared/style/Custom_icons.dart';
import 'package:social_app/shared/widgets/conditional_builder.dart';
import 'package:social_app/shared/widgets/expandable_text.dart';
import 'package:social_app/shared/utils/language_utils.dart';

class FeedsScreen extends StatefulWidget {
  const FeedsScreen({super.key});

  @override
  State<FeedsScreen> createState() => _FeedsScreenState();
}

class _FeedsScreenState extends State<FeedsScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SocialCubit, States>(
      listener: (context, state) {
        if (state is PostLikeSuccessState) {
          // يمكن إضافة رسالة نجاح للإعجاب
        } else if (state is PostLikeErrorState) {
          showSnakBar(
            context: context,
            msg: "Error liking post: ${state.error}",
            color: Colors.red,
          );
        }
      },
      builder: (context, state) {
        SocialCubit cubit = SocialCubit.get(context);

        return conditionalBuilder(
          condition: cubit.posts.isNotEmpty,
          builder: (context) => SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Header Card
                Container(
                  width: double.infinity,
                  child: Card(
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    margin: const EdgeInsets.all(8),
                    elevation: 10,
                    child: Stack(
                      children: [
                        Image.network(
                          "https://i.pinimg.com/1200x/5a/61/8b/5a618b30dff5299509a3b94675ff547e.jpg",
                          fit: BoxFit.cover,
                          height: 140,
                          width: double.infinity,
                        ),
                      ],
                    ),
                  ),
                ),

                // Posts List
                ListView.separated(
                  reverse: true,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) =>
                      buildPostItem(cubit.posts[index], context, index),
                  itemCount: cubit.posts.length,
                  separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(height: 8),
                ),
                const SizedBox(height: 5),
              ],
            ),
          ),
          fallback: (context) => const Center(child: CircularProgressIndicator()),
          context: context,
        );
      },
    );
  }
}

Widget buildPostItem(PostModel model, BuildContext context, int index) {
  SocialCubit cubit = SocialCubit.get(context);

  return SizedBox(
    width: double.infinity,
    child: Card(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      elevation: 10,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Post Header - User Info
            Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundImage: NetworkImage(model.image ?? ""),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            model.name ?? "user",
                            style: const TextStyle(fontSize: 15),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.check_circle,
                            color: Colors.blue[800],
                            size: 15,
                          )
                        ],
                      ),
                      Align(
                        alignment: AlignmentDirectional.topStart,
                        child: Text(
                          model.dateTime ?? "",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.more_horiz_outlined, size: 17),
                )
              ],
            ),

            // Divider
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Container(
                width: double.infinity,
                color: Colors.grey[300],
                height: 1,
              ),
            ),

            // Post Text
            ExpandableText(
              text: model.text ?? "",
              style: const TextStyle(fontSize: 13),
              maxLines: 5,
            ),

            const SizedBox(height: 5),

            // Hashtags
            Container(
              width: double.infinity,
              child: Wrap(
                children: [
                  InkWell(
                    onTap: () {},
                    child: const Text(
                      "#ArtificialIntelegent",
                      style: TextStyle(fontSize: 13, color: Colors.blue),
                    ),
                  ),
                  InkWell(
                    onTap: () {},
                    child: const Text(
                      "#ArtificialIntelegent",
                      style: TextStyle(fontSize: 13, color: Colors.blue),
                    ),
                  ),
                  InkWell(
                    onTap: () {},
                    child: const Text(
                      "#ArtificialIntelegent",
                      style: TextStyle(fontSize: 13, color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ),

            // Post Image
            if (model.postImage != "")
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    image: DecorationImage(
                      image: NetworkImage(model.postImage!),
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
              ),

            // Likes and Comments Count
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  // Likes Count
                  InkWell(
                    onTap: () {},
                    child: Row(
                      children: [
                        const Icon(
                          Icons.favorite,
                          color: Colors.red,
                          size: 19,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          "${cubit.likes[index]}",
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        )
                      ],
                    ),
                  ),
                  const Spacer(),

                  // Comments Count - مع إمكانية الضغط لفتح شاشة التعليقات
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('posts')
                        .doc(cubit.postsId[index])
                        .collection('comments')
                        .snapshots(),
                    builder: (context, snapshot) {
                      int commentsCount = 0;
                      if (snapshot.hasData) {
                        commentsCount = snapshot.data!.docs.length;
                      }

                      return InkWell(
                        onTap: () {
                          // فتح شاشة التعليقات عند الضغط على أيقونة التعليقات
                          navigateTo(
                            context,
                            CommentsScreen(postId: cubit.postsId[index]),
                          );
                        },
                        child: Row(
                          children: [
                            const Icon(
                              Icons.comment,
                              color: Colors.amberAccent,
                              size: 19,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              "$commentsCount",
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Divider
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                width: double.infinity,
                color: Colors.grey[300],
                height: 1,
              ),
            ),

            // Action Buttons
            Row(
              children: [
                // User Avatar
                CircleAvatar(
                  radius: 18,
                  backgroundImage: NetworkImage(
                    cubit.userModel?.image ?? "",
                  ),
                ),
                const SizedBox(width: 15),

                // Write Comment Text
                Expanded(
                  child: InkWell(
                    onTap: () {
                      navigateTo(
                        context,
                        CommentsScreen(postId: cubit.postsId[index]),
                      );
                    },
                    child: Text(
                      "Write a comment ...",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),

                // Like Button
                InkWell(
                  onTap: () {
                    cubit.postLike(cubit.postsId[index]);
                  },
                  child: Row(
                    children: [
                      const Icon(Icons.thumb_up_off_alt),
                      Text(
                        "Like",
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),

                // Share Button
                InkWell(
                  onTap: () {
                    showSnakBar(
                      context: context,
                      msg: "Share feature coming soon!",
                      color: Colors.blue,
                    );
                  },
                  child: Row(
                    children: [
                      const Icon(Icons.mobile_screen_share_outlined),
                      Text(
                        "Share",
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    ),
  );
}