import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The app's small Siri bridge, replacing the discontinued plugin.
class FlutterSiriSuggestions {
  FlutterSiriSuggestions._();

  static final FlutterSiriSuggestions instance = FlutterSiriSuggestions._();
  static const MethodChannel _channel = MethodChannel('manji/siri_suggestions');

  bool get _isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> configure({
    required FutureOr<void> Function(Map<String, Object?>) onLaunch,
  }) async {
    if (!_isSupported) return;
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'onLaunch') {
        await onLaunch(
          Map<String, Object?>.from(call.arguments as Map<Object?, Object?>),
        );
      }
    });
    await _channel.invokeMethod<void>('configure');
  }

  Future<void> buildActivity(FlutterSiriActivity activity) async {
    if (!_isSupported) return;
    await _channel.invokeMethod<void>('buildActivity', <String, Object?>{
      'title': activity.title,
      'userInfo': <String, String>{'key': activity.key},
      'requiredUserInfoKeys': <String>['key'],
      'isEligibleForSearch': activity.isEligibleForSearch,
      'isEligibleForPrediction': activity.isEligibleForPrediction,
      'contentDescription': activity.contentDescription,
      'suggestedInvocationPhrase': activity.suggestedInvocationPhrase,
    });
  }
}

class FlutterSiriActivity {
  const FlutterSiriActivity(
    this.title,
    this.key, {
    this.isEligibleForSearch = true,
    this.isEligibleForPrediction = true,
    this.contentDescription,
    this.suggestedInvocationPhrase,
  });

  final String key;
  final String title;
  final bool isEligibleForSearch;
  final bool isEligibleForPrediction;
  final String? contentDescription;
  final String? suggestedInvocationPhrase;
}
