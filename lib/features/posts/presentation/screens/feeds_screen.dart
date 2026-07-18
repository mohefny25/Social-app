import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/features/home/presentation/cubit/social_cubit.dart';
import 'package:social_app/features/home/presentation/cubit/social_states.dart';
import 'package:social_app/features/posts/data/models/post_model.dart';
import 'package:social_app/features/posts/presentation/screens/comments_screen.dart';
import 'package:social_app/core/widgets/components.dart';
import 'package:social_app/core/widgets/expandable_text.dart';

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
        if (state is PostLikeErrorState) {
          showSnakBar(
            context: context,
            msg: "Error liking post: ${state.error}",
            color: Colors.red,
          );
        }
      },
      builder: (context, state) {
        final cubit = SocialCubit.get(context);

        if (state is GetPostsErrorState && cubit.posts.isEmpty) {
          return _FeedMessage(
            icon: Icons.error_outline,
            message: "Couldn't load the feed.\n${state.error}",
            onRetry: cubit.getPosts,
          );
        }

        if (cubit.posts.isEmpty) {
          if (state is GetPostsLoadingState) {
            return const Center(child: CircularProgressIndicator());
          }
          return _FeedMessage(
            icon: Icons.feed_outlined,
            message: "No posts yet.\nBe the first to share something!",
            onRetry: cubit.getPosts,
          );
        }

        // Newest first: posts are stored oldest-first, so walk them in reverse.
        // index 0 is the header; post at list position `length - index`.
        return RefreshIndicator(
          onRefresh: cubit.getPosts,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            itemCount: cubit.posts.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) return const _FeedHeader();
              final postIndex = cubit.posts.length - index;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: buildPostItem(cubit.posts[postIndex], context, postIndex),
              );
            },
          ),
        );
      },
    );
  }
}

/// Decorative banner shown at the top of the feed.
class _FeedHeader extends StatelessWidget {
  const _FeedHeader();

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAliasWithSaveLayer,
      margin: const EdgeInsets.all(8),
      elevation: 10,
      child: CachedNetworkImage(
        imageUrl:
            "https://i.pinimg.com/1200x/5a/61/8b/5a618b30dff5299509a3b94675ff547e.jpg",
        fit: BoxFit.cover,
        height: 140,
        width: double.infinity,
        placeholder: (context, url) => const SizedBox(
          height: 140,
          child: Center(child: CircularProgressIndicator()),
        ),
        errorWidget: (context, url, error) =>
            const SizedBox(height: 140, child: Icon(Icons.broken_image)),
      ),
    );
  }
}

/// Full-screen empty/error placeholder with a retry action.
class _FeedMessage extends StatelessWidget {
  const _FeedMessage({
    required this.icon,
    required this.message,
    required this.onRetry,
  });

  final IconData icon;
  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text("Retry"),
            ),
          ],
        ),
      ),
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
                  backgroundImage: CachedNetworkImageProvider(model.image ?? ""),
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
            SizedBox(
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
                      image: CachedNetworkImageProvider(model.postImage!),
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
                  backgroundImage: CachedNetworkImageProvider(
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