import 'package:flutter/material.dart';

/// Model class for walkthrough
class WalkThroughElementModel {
  String? title;
  String? subTitle;
  Color? color;
  Map<String, dynamic>? data;

  /// Peut être une URL d'image ou un chemin d'asset
  String? image;

  WalkThroughElementModel({
    this.title,
    this.subTitle,
    this.image,
    this.color,
    this.data,
  });
}
