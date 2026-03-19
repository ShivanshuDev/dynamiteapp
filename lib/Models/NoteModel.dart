import 'package:flutter/material.dart';

class Note {
  String title;
  String content;
  int titleBgColor;
  int contentBgColor;
  List<String> images;
  List<String> audio;
  List<String> links;
  bool isPinned;
  bool isFavorite;

  Note({
    required this.title,
    required this.content,
    required this.titleBgColor,
    required this.contentBgColor,
    this.images = const [],
    this.audio = const [],
    this.links = const [],
    this.isPinned = false,
    this.isFavorite = false,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      title: json['title'],
      content: json['content'],
      titleBgColor: json['titleBgColor'],
      contentBgColor: json['contentBgColor'],
      images: List<String>.from(json['images']),
      audio: List<String>.from(json['audio']),
      links: List<String>.from(json['links']),
      isPinned: json['isPinned'],
      isFavorite: json['isFavorite'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
    'title': title,
    'content': content,
    'titleBgColor': titleBgColor,
    'contentBgColor': contentBgColor,
    'images': images,
    'audio': audio,
    'links': links,
    'isPinned': isPinned,
    'isFavorite': isFavorite,
    };
    }
}