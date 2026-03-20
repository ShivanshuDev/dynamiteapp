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
  double fontSize;
  int fontColor;
  bool isBold;
  bool isItalic;
  bool isUnderline;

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
    this.fontSize = 16.0,
    this.fontColor = 0xFF000000,
    this.isBold = false,
    this.isItalic = false,
    this.isUnderline = false,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      title: json['title'],
      content: json['content'],
      titleBgColor: json['titleBgColor'],
      contentBgColor: json['contentBgColor'],
      images: json['images'] != null ? List<String>.from(json['images']) : [],
      audio: json['audio'] != null ? List<String>.from(json['audio']) : [],
      links: json['links'] != null ? List<String>.from(json['links']) : [],
      isPinned: json['isPinned'] ?? false,
      isFavorite: json['isFavorite'] ?? false,
      fontSize: (json['fontSize'] ?? 16.0).toDouble(),
      fontColor: json['fontColor'] ?? 0xFF000000,
      isBold: json['isBold'] ?? false,
      isItalic: json['isItalic'] ?? false,
      isUnderline: json['isUnderline'] ?? false,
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
      'fontSize': fontSize,
      'fontColor': fontColor,
      'isBold': isBold,
      'isItalic': isItalic,
      'isUnderline': isUnderline,
    };
  }
}