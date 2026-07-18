import 'dart:ui';

import 'package:flutter/cupertino.dart';

class PostModel{
  String? uId;
  String? name;
  String? image;
  String? dateTime;
  String? text;
  String? postImage;
  String? comment;
  PostModel({
    this.uId,
    this.name,
    this.image,
  this.dateTime,
  this.text,
  this.postImage,
    this.comment
  });
  PostModel.fromJson(Map<String,dynamic>json){
    uId=json['uId'];
    name=json['name'];
    image=json['image']??"";
    dateTime=json['dateTime']??"";
    text=json['text']??"";
    postImage=json['postImage']??"";
    comment=json['comment']??"";
  }
  Map<String,dynamic> toMap(){
    return {
      'uId':uId,
      'name':name,
      "image":image,
      "dateTime":dateTime,
      "text":text,
      "postImage":postImage,
      "comment":comment
    };
  }

}