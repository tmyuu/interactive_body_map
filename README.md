# Interactive Body Map (インタラクティブ人体マップ)

Flutterアプリで利用できる、レスポンシブでインタラクティブな人体マップウィジェットです。

**「正規化座標（Normalized Coordinates）」** を採用しており、スマートフォン、タブレット、Webなど、画面サイズやアスペクト比が異なるデバイス間でも、ピンの位置や大きさがズレることなく正確に表示・同期されます。

## 特徴 (Features)

* 📱 **完全レスポンシブ**: 座標とサイズを `0.0`〜`1.0` の正規化データとして扱うため、どんな画面サイズでも解剖学的に正しい位置にピンを表示します。

* 👆 **ドラッグで新規作成**: 余白部分をドラッグすることで、直感的にピンを作成できます。ドラッグの距離がピンのサイズ（範囲）になります。

* 🤏 **ピンチ操作でサイズ変更**: 既存のピンを選択し、2本指でピンチイン・アウトすることで、症状の範囲（円の大きさ）を調整できます。

* ↔️ **移動もスムーズ**: 既存のピンをドラッグするだけで位置を修正できます。

* 🎨 **デザインカスタマイズ**: アプリのテーマカラーに合わせて、ピンの色、枠線、選択時のハイライト色を自由に設定可能です。

* 🗑️ **ダブルタップで削除**: ピンをダブルタップするだけで削除できます。

## インストール (Installation)

`pubspec.yaml` に以下を追加します。

```yaml
dependencies:
  interactive_body_map:
    path: ./  # ローカルパッケージの場合
    # git: url... # GitHub経由の場合
```

## 使い方 (Usage)

`InteractiveBodyMap` ウィジェットを配置するだけで、すぐに人体マップ機能を利用できます。

```dart
import 'package:flutter/material.dart';
import 'package:interactive_body_map/interactive_body_map.dart';

class BodyMapExample extends StatefulWidget {
  const BodyMapExample({super.key});

  @override
  State<BodyMapExample> createState() => _BodyMapExampleState();
}

class _BodyMapExampleState extends State<BodyMapExample> {
  // ピンのデータを管理するリスト
  List<BodyPin> _pins = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('人体マップデモ')),
      body: InteractiveBodyMap(
        pins: _pins,
        
        // --- デザインのカスタマイズ ---
        pinColor: Colors.red.withValues(alpha: 0.6), // ピンの色
        pinBorderColor: Colors.white,                // 枠線の色
        selectedPinBorderColor: Colors.blue,         // 選択時の強調色

        // --- コールバック (データの保存・更新) ---
        
        // 1. 新規作成時 (DBへのINSERT処理などを記述)
        onPinCreated: (newPin) {
          setState(() {
            _pins.add(newPin);
          });
          // 例: DB.insert(newPin);
        },

        // 2. 編集・移動時 (DBへのUPDATE処理などを記述)
        onPinChanged: (updatedPin) {
          setState(() {
            final index = _pins.indexWhere((p) => p.id == updatedPin.id);
            if (index != -1) {
              _pins[index] = updatedPin;
            }
          });
        },

        // 3. 削除時 (DBへのDELETE処理などを記述)
        onPinDeleted: (pinId) {
          setState(() {
            _pins.removeWhere((p) => p.id == pinId);
          });
        },
      ),
    );
  }
}
```

## データモデル: BodyPin

データベースへの保存には、以下の `BodyPin` クラスのプロパティを使用してください。すべての座標データは `double` 型の正規化された値です。

| プロパティ名 | 型 | 説明 |
|:---|:---|:---|
| `id` | `String` | ピンの一意なID（UUIDやタイムスタンプ等） |
| `normalizedPosition` | `Offset` | 画像の左上を(0,0)、右下を(1,1)とした時の座標 |
| `normalizedRadius` | `double` | 画像の横幅に対する半径の割合 (0.0〜1.0) |
| `metaData` | `Map?` | 症状の詳細などを保存するための予備フィールド |

### データベース保存の例 (JSON)
```json
{
  "id": "1763082551451",
  "position_x": 0.411328,
  "position_y": 0.445612,
  "radius_normalized": 0.0521,
  "created_at": "2025-01-01T10:00:00Z"
}
```
※ 精度維持のため、少数は丸めずにそのまま保存することを推奨します。

## 仕組みについて

このパッケージは、絶対ピクセル値ではなく **「相対位置（パーセンテージ）」** を保存するアーキテクチャを採用しています。

これにより、iPhone SEのような小さな画面で記録した「肩の痛み」のデータを、iPad ProやPCのような大きな画面で開いても、座標がズレることなく「肩の位置」に正確に復元されます。

## ライセンス (License)

MIT
