import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keyless/device.dart';
import 'package:keyless/main.dart';
import 'package:material_ui/material_ui.dart';

/// The Android side, played by a few maps.
class FakePhone {
  final status = {'microphone': true, 'accessibility': true, 'running': true, 'battery': false};
  final settings = <String, Object>{
    'enabled': true,
    'removeFillers': true,
    'normalizeKurdish': true,
    'livePreview': true,
    'haptics': true,
    'keepHistory': true,
    'setupDone': true,
    'uiLang': 'ckb',
    'bubbleScale': 1.0,
    'version': '1.0.0',
    'languages': ['ku-Sorani'],
    'words': <String>[],
  };
  List<Map<String, Object?>> history = [];
  final calls = <String>[];

  Map<String, Object?> pack(String id, List<(String, String, String)> languages, {bool installed = false, bool bundled = false}) => {
    'id': id,
    'bytes': 36787158,
    'bundled': bundled,
    'installed': installed,
    'got': null,
    'languages': [for (final (c, n, nat) in languages) {'code': c, 'name': n, 'native': nat}],
  };

  late final packs = [
    pack('ku', [('ku-Sorani', 'Kurdish (Sorani)', 'کوردیی سۆرانی'), ('ku-Kurmanji', 'Kurdish (Kurmanji)', 'Kurmancî')], installed: true, bundled: true),
    pack('en-ru-uk', [('en', 'English', 'English')]),
  ];

  void send(String what, [Object? value]) => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
    'keyless/events',
    const StandardMethodCodec().encodeSuccessEnvelope({'what': what, 'value': value}),
    null,
  );

  Future<Object?> answer(MethodCall c) async {
    calls.add('${c.method} ${c.arguments ?? ''}'.trim());
    switch (c.method) {
      case 'status':
        return status;
      case 'settings':
        return settings;
      case 'history':
        return history;
      case 'packs':
        return packs;
      case 'set':
        final a = c.arguments as Map;
        settings[a['key'] as String] = a['value'] as Object;
        send('settings');
      case 'clearHistory':
        history = [];
        send('history');
    }
    return null;
  }
}

void main() {
  late FakePhone phone;

  Future<void> open(WidgetTester t, {double textScale = 1}) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 3;
    t.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final m = t.binding.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('keyless'), phone.answer);
    m.setMockMethodCallHandler(const MethodChannel('keyless/events'), (_) async => null);
    final d = Device();
    await d.start();
    await t.pumpWidget(Keyless(device: d));
    await t.pumpAndSettle();
  }

  setUp(() => phone = FakePhone());

  testWidgets('setup can only be finished with both permissions', (t) async {
    phone.settings['setupDone'] = false;
    phone.status['accessibility'] = phone.status['running'] = false;
    await open(t);
    final start = find.widgetWithText(FilledButton, 'دەستپێکردن بە Keyless کوردی');
    expect(t.widget<FilledButton>(start).onPressed, isNull);
    phone.status['accessibility'] = phone.status['running'] = true;
    phone.send('service');
    await t.pumpAndSettle();
    await t.tap(start);
    await t.pumpAndSettle();
    expect(find.text('تاقی بکەرەوە'), findsOneWidget);
  });

  testWidgets('dialect switcher toggles Sorani, Kurmanji, and Auto offline', (t) async {
    await open(t);
    await t.tap(find.text('Kurmancî'));
    await t.pumpAndSettle();
    expect(phone.settings['languages'], ['ku-Kurmanji']);
    await t.tap(find.text('هەردووکیان'));
    await t.pumpAndSettle();
    expect(phone.settings['languages'], ['ku-Sorani', 'ku-Kurmanji']);
    await t.tap(find.text('سۆرانی'));
    await t.pumpAndSettle();
    expect(phone.settings['languages'], ['ku-Sorani']);
  });

  testWidgets('home says what is missing', (t) async {
    phone.status['running'] = false;
    await open(t);
    expect(find.textContaining('ئەندرۆید ڕایگرتووە'), findsOneWidget);
    expect(find.text('مایکرۆفۆن'), findsNothing);
  });

  testWidgets('history shows, and clears only after asking', (t) async {
    phone.history = [
      {'id': DateTime.now().millisecondsSinceEpoch, 'text': 'سڵاو، چۆنیت؟', 'app': 'Telegram', 'lang': 'ku-Sorani', 'seconds': 2.0},
    ];
    await open(t);
    expect(find.text('سڵاو، چۆنیت؟'), findsOneWidget);
    expect(find.textContaining('Telegram'), findsOneWidget);
    await t.tap(find.text('سڕینەوە'));
    await t.pumpAndSettle();
    await t.tap(find.text('پاشگەزبوونەوە'));
    await t.pumpAndSettle();
    expect(find.text('سڵاو، چۆنیت؟'), findsOneWidget);
    await t.tap(find.text('سڕینەوە'));
    await t.pumpAndSettle();
    await t.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('سڕینەوە')));
    await t.pumpAndSettle();
    expect(find.text('سڵاو، چۆنیت؟'), findsNothing);
  });

  testWidgets('choosing a language downloads its pack; the last one stays', (t) async {
    await open(t);
    await t.tap(find.byTooltip('ڕێکخستنەکان'));
    await t.pumpAndSettle();
    await t.tap(find.text('زمانەکان'));
    await t.pumpAndSettle();
    await t.tap(find.text('کوردیی سۆرانی').first);
    await t.pump();
    expect(find.text('لانیکەم یەک زمان بهێڵەوە.'), findsOneWidget);
    await t.tap(find.text('English'));
    await t.pumpAndSettle();
    expect(phone.calls, contains('download en-ru-uk'));
    expect(phone.settings['languages'], ['ku-Sorani', 'en']);
  });

  testWidgets('words are added once and removed', (t) async {
    await open(t);
    await t.tap(find.byTooltip('ڕێکخستنەکان'));
    await t.pumpAndSettle();
    await t.tap(find.text('وشەکانی تۆ'));
    await t.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await t.enterText(find.byType(TextField), '  هەولێر ');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
    }
    expect(phone.settings['words'], ['هەولێر']);
    await t.tap(find.byTooltip('سڕینەوەی هەولێر'));
    await t.pumpAndSettle();
    expect(phone.settings['words'], isEmpty);
  });

  testWidgets('nothing overflows with very large text', (t) async {
    phone.settings['setupDone'] = false;
    phone.status.updateAll((_, _) => false);
    await open(t, textScale: 2);
    phone.settings['setupDone'] = true;
    phone.send('settings');
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('ڕێکخستنەکان'));
    await t.pumpAndSettle();
    await t.drag(find.byType(ListView), const Offset(0, -900));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}
