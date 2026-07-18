import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:social_app/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:social_app/features/chat/presentation/cubit/chat_states.dart';
import 'package:social_app/features/chat/data/models/message_model.dart';
import 'package:social_app/features/users/data/models/user_model.dart';
import 'package:social_app/core/constants/constants.dart';
import 'package:social_app/core/widgets/conditional_builder.dart';

class ChatDetailsScreen extends StatefulWidget {
  final UserModel? userModel;

  const ChatDetailsScreen({super.key, this.userModel});

  @override
  State<ChatDetailsScreen> createState() => _ChatDetailsScreenState();
}

class _ChatDetailsScreenState extends State<ChatDetailsScreen> {
  final TextEditingController messageController = TextEditingController();

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final peerId = widget.userModel?.uId ?? "";
    return BlocProvider(
      create: (_) =>
          ChatCubit(currentUserId: uId ?? "")..subscribeToMessages(peerId),
      child: BlocConsumer<ChatCubit, ChatStates>(
        listener: (context, state) {
          if (state is ChatMessageSentState) {
            messageController.clear();
          }
        },
        builder: (context, state) {
          final cubit = ChatCubit.get(context);
          return Scaffold(
            appBar: AppBar(
              titleSpacing: 0,
              title: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage:
                        CachedNetworkImageProvider(widget.userModel?.image ?? ""),
                  ),
                  const SizedBox(width: 15),
                  Text(widget.userModel?.name ?? "user"),
                ],
              ),
            ),
            body: conditionalBuilder(
              condition: cubit.messages.isNotEmpty,
              builder: (context) => Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      physics: const ScrollPhysics(),
                      itemBuilder: (context, index) {
                        final message = cubit.messages[index];
                        return cubit.isMine(message)
                            ? buildMyMessage(message)
                            : buildReceiverMessage(message);
                      },
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 15),
                      itemCount: cubit.messages.length,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: TextFormField(
                                controller: messageController,
                                onFieldSubmitted: (value) => cubit.sendMessage(
                                  receiverId: peerId,
                                  text: value,
                                ),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  hintText: "write a message ...",
                                  hintStyle: TextStyle(color: Colors.grey),
                                ),
                              ),
                            ),
                          ),
                          MaterialButton(
                            child: const Icon(Icons.send, size: 40),
                            onPressed: () => cubit.sendMessage(
                              receiverId: peerId,
                              text: messageController.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              context: context,
              fallback: (context) =>
                  const Center(child: Text("Say hello 👋")),
            ),
          );
        },
      ),
    );
  }
}

Widget buildMyMessage(MessageModel messageModel) => Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: const BorderRadiusDirectional.only(
              bottomEnd: Radius.circular(10),
              topEnd: Radius.circular(10),
              topStart: Radius.circular(10),
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          child: Text(messageModel.text ?? ""),
        ),
      ),
    );

Widget buildReceiverMessage(MessageModel messageModel) => Align(
      alignment: Alignment.topRight,
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.blueAccent[100],
            borderRadius: const BorderRadiusDirectional.only(
              bottomStart: Radius.circular(10),
              topEnd: Radius.circular(10),
              topStart: Radius.circular(10),
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          child: Text(messageModel.text ?? ""),
        ),
      ),
    );
