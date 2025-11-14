import 'dart:convert'; // JSON出力のために追加
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:interactive_body_map/interactive_body_map.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => MaterialApp(
        // ignore: deprecated_member_use
        useInheritedMediaQuery: true,
        locale: DevicePreview.locale(context),
        builder: DevicePreview.appBuilder,
        home: const MyApp(),
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          scaffoldBackgroundColor: Colors.grey[50],
        ),
      ),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ValueNotifier<List<BodyPin>> _pins = ValueNotifier([]);

  // JSONを見やすく整形するためのエンコーダー
  static const _jsonEncoder = JsonEncoder.withIndent('  ');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Interactive Body Map'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16.0),
              child: ValueListenableBuilder<List<BodyPin>>(
                valueListenable: _pins,
                builder: (context, pins, child) {
                  return InteractiveBodyMap(
                    pins: pins,
                    // アプリのテーマに合わせたピンの色設定
                    pinColor: Colors.teal.withValues(alpha: 0.6),
                    pinBorderColor: Colors.white,
                    selectedPinBorderColor: Colors.orange,

                    // ■ 1. 新規作成 (DB保存用データ出力)
                    onPinCreated: (newPin) {
                      // DBに保存すべき「生データ」のマップを作成
                      final dbRecord = {
                        'id': newPin.id,
                        'position_x': newPin.normalizedPosition.dx, // double型
                        'position_y': newPin.normalizedPosition.dy, // double型
                        'radius_normalized': newPin.normalizedRadius, // double型
                        'created_at': DateTime.now().toIso8601String(),
                      };

                      debugPrint("💾 [DB INSERT] 新規データを保存します:");
                      debugPrint(_jsonEncoder.convert(dbRecord));

                      _pins.value = [..._pins.value, newPin];
                    },

                    // ■ 2. 編集 (DB更新用データ出力)
                    onPinChanged: (updatedPin) {
                      final index = _pins.value.indexWhere(
                        (p) => p.id == updatedPin.id,
                      );
                      if (index != -1) {
                        final newList = List<BodyPin>.from(_pins.value);
                        newList[index] = updatedPin;
                        _pins.value = newList;

                        // DB更新用データ
                        final dbUpdateRecord = {
                          'id': updatedPin.id,
                          'position_x': updatedPin.normalizedPosition.dx,
                          'position_y': updatedPin.normalizedPosition.dy,
                          'radius_normalized': updatedPin.normalizedRadius,
                          'updated_at': DateTime.now().toIso8601String(),
                        };

                        debugPrint("💾 [DB UPDATE] データを更新します:");
                        debugPrint(_jsonEncoder.convert(dbUpdateRecord));
                      }
                    },

                    // ■ 3. 削除 (DB削除用クエリ出力)
                    onPinDeleted: (pinId) {
                      // DB削除用クエリ
                      final dbDeleteQuery = {'id': pinId};

                      debugPrint("🔥 [DB DELETE] データを削除します:");
                      debugPrint(_jsonEncoder.convert(dbDeleteQuery));

                      _pins.value = _pins.value
                          .where((p) => p.id != pinId)
                          .toList();

                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('ピンを削除しました'),
                          duration: Duration(milliseconds: 800),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 15,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.storage, size: 22, color: Colors.teal),
                    SizedBox(width: 10),
                    Text(
                      "DBデータプレビュー",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.teal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  "コンソールログを確認してください。\nDBに保存すべき正規化されたJSONデータが出力されます。",
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuideItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Text(
            "$title: ",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          Expanded(
            child: Text(
              description,
              style: TextStyle(fontSize: 14, color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }
}
