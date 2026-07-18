import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_app/cubit/cubit.dart';
import 'package:social_app/cubit/states.dart';
import 'package:social_app/models/message_model.dart';
import 'package:social_app/models/user_model.dart';
import 'package:social_app/shared/widgets/conditional_builder.dart';

class ChatDetailsScreen extends StatelessWidget {
  UserModel? userModel;
  var messageController =TextEditingController();


  ChatDetailsScreen({super.key, 
    this.userModel
  });

  @override
  Widget build(BuildContext context) {
    SocialCubit cubit =SocialCubit.get(context);
    return Builder(
      builder: (context) {
        cubit.getMessages(receiverId: userModel?.uId??"");
        return BlocConsumer<SocialCubit, States>(
          listener: (context, state) {
            // TODO: implement listener
          },
          builder: (context, state) {
            return Scaffold(
              appBar: AppBar(
                titleSpacing: 0,
                title: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundImage: NetworkImage(userModel?.image ?? ""),
                    ),
                    const SizedBox(width: 15,),
                    Text(userModel?.name ?? "user")
                  ],
                ),
              ),
              body: conditionalBuilder(
                condition: cubit.messages.isNotEmpty,
                builder: (context)=>Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        physics: const ScrollPhysics(),
                          itemBuilder: (context,index) {
                            var message =cubit.messages[index];
                            if(cubit.userModel?.uId == message.senderId){
                              return buildMyMessage(message);
                            }else{
                              return buildReceiverMessage(message);
                            }
                          },
                          separatorBuilder: (context,index)=>Container(height: 15,),
                          itemCount: cubit.messages.length),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        clipBehavior: Clip.antiAliasWithSaveLayer,
                        decoration: BoxDecoration(
                            border: Border.all(
                                color: Colors.grey
                            ),
                            borderRadius: BorderRadius.circular(15)
                        ),


                        child: Row(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: TextFormField(
                                  controller: messageController,
                                  decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      hintText: "write a message ...",
                                      hintStyle: TextStyle(color: Colors.grey)

                                  ),
                                ),
                              ),
                            ),
                            MaterialButton(
                                child: const Icon(Icons.send, size: 40,),
                                onPressed: () {
                                  cubit.sendMessage(
                                      receiverId: userModel?.uId??"",
                                      dateTime: DateTime.now().toString(),
                                      text: messageController.text);
                                })
                          ],
                        ),
                      ),
                    )
                  ],
                ),
                context: context,
                fallback: (context)=>const Center(child: CircularProgressIndicator(),)

              ),
            );
          },
        );
      }
    );
  }
}
Widget buildMyMessage(MessageModel messageModel)=>Align(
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
            )

        ),
        padding: const EdgeInsets.symmetric(
            vertical: 5,
            horizontal: 10
        ),
        child: Text(messageModel.text??"")),
  ),
);
Widget buildReceiverMessage(MessageModel messageModel)=>Align(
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
            )

        ),
        padding: const EdgeInsets.symmetric(
            vertical: 5,
            horizontal: 10
        ),
        child: Text(messageModel.text??"")),
  ),
);

