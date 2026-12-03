import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanji_dictionary/resource/siri_suggestions.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel channel = MethodChannel('manji/siri_suggestions');
  final List<MethodCall> calls = <MethodCall>[];

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
          calls.add(call);
          return null;
        });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
    'Siri activity carries the kanji required to reopen its detail',
    () async {
      await FlutterSiriSuggestions.instance.buildActivity(
        const FlutterSiriActivity(
          'Study 漢',
          '漢',
          contentDescription: 'Chinese',
        ),
      );
      expect(calls.single.method, 'buildActivity');
      final Map<dynamic, dynamic> arguments =
          calls.single.arguments as Map<Object?, Object?>;
      expect(arguments['title'], 'Study 漢');
      expect(arguments['userInfo'], <String, String>{'key': '漢'});
      expect(arguments['requiredUserInfoKeys'], <String>['key']);
      expect(arguments['contentDescription'], 'Chinese');
    },
  );

  test(
    'Siri bridge leaves Android free of unsupported channel calls',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      await FlutterSiriSuggestions.instance.configure(
        onLaunch: (Map<String, Object?> message) {},
      );
      await FlutterSiriSuggestions.instance.buildActivity(
        const FlutterSiriActivity('漢', '漢'),
      );
      expect(calls, isEmpty);
    },
  );
}
