import 'dart:io';
import 'package:flutter/services.dart';

class PlatformBridge {
  static const channel = MethodChannel('playlist/platform');
  static Future<Map<String, dynamic>> metadata(String path) async {
    if (!Platform.isAndroid && !Platform.isIOS) return {};
    try {
      return Map<String, dynamic>.from(
        await channel.invokeMethod('metadata', {'path': path}) ?? {},
      );
    } on PlatformException {
      return {};
    } on MissingPluginException {
      return {};
    }
  }

  static Future<void> updateWidget({
    required String title,
    required String artist,
    required bool playing,
    String? artwork,
  }) async {
    if (!Platform.isAndroid) return;
    try {
      await channel.invokeMethod('updateWidget', {
        'title': title,
        'artist': artist,
        'playing': playing,
        'artwork': artwork,
      });
    } on PlatformException {
      /* Widget failure must not stop audio. */
    } on MissingPluginException {
      /* No Android widget on other hosts. */
    }
  }
}
