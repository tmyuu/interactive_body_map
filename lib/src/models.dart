import 'package:flutter/material.dart';

/// ピンのデータを表すモデルクラス
class BodyPin {
  /// ピンの一意なID
  final String id;

  /// 画像上の正規化された位置 (0.0 〜 1.0)
  final Offset normalizedPosition;

  /// 画像の横幅に対する割合としての正規化された半径 (0.0 〜 1.0)
  final double normalizedRadius;

  /// 任意の追加データ
  final Map<String, dynamic>? metaData;

  const BodyPin({
    required this.id,
    required this.normalizedPosition,
    required this.normalizedRadius,
    this.metaData,
  });
}
