import 'color_mode.dart';

/// 文件領域實體（Clean Architecture 的核心 domain model）。
///
/// 憲章鐵則：**永遠保留原圖** —— [originalImagePath] 不可被覆蓋；
/// AI 修圖結果另存於 [editedImagePath]，可重新產生或還原。
///
/// 目前為手寫不可變 model（未用 codegen，理由見 `docs/DECISIONS.md` 第 6 點）；
/// 待 freezed 4 正式版釋出後改為 freezed（機械式重構）。
class Document {
  const Document({
    required this.id,
    required this.originalImagePath,
    required this.title,
    required this.colorMode,
    required this.createdAt,
    required this.updatedAt,
    this.editedImagePath,
    this.ocrText,
    this.isFavorite = false,
  });

  /// 唯一識別碼。
  final String id;

  /// 原始照片路徑（永久保留、**禁止覆蓋**）。
  final String originalImagePath;

  /// AI 修圖後的圖片路徑（可重新產生／還原；未修圖時為 null）。
  final String? editedImagePath;

  /// 文件名稱（M1 由預設／使用者；M2 起由 AI 命名）。
  final String title;

  /// OCR 全文（M2 起填入，供全文搜尋）。
  final String? ocrText;

  /// 色彩模式（預設彩色）。
  final ColorMode colorMode;

  /// 是否收藏。
  final bool isFavorite;

  /// 建立時間。
  final DateTime createdAt;

  /// 最後修改時間。
  final DateTime updatedAt;

  /// 目前對外顯示用的圖片：優先修圖版，否則原圖。
  String get displayImagePath => editedImagePath ?? originalImagePath;

  Document copyWith({
    String? id,
    String? originalImagePath,
    String? editedImagePath,
    String? title,
    String? ocrText,
    ColorMode? colorMode,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Document(
      id: id ?? this.id,
      originalImagePath: originalImagePath ?? this.originalImagePath,
      editedImagePath: editedImagePath ?? this.editedImagePath,
      title: title ?? this.title,
      ocrText: ocrText ?? this.ocrText,
      colorMode: colorMode ?? this.colorMode,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// 序列化為 JSON Map（存入 Hive；憲章的離線優先與同步皆以此為基礎）。
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'originalImagePath': originalImagePath,
      'editedImagePath': editedImagePath,
      'title': title,
      'ocrText': ocrText,
      'colorMode': colorMode.name,
      'isFavorite': isFavorite,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] as String,
      originalImagePath: json['originalImagePath'] as String,
      editedImagePath: json['editedImagePath'] as String?,
      title: json['title'] as String,
      ocrText: json['ocrText'] as String?,
      colorMode: ColorMode.values.byName(json['colorMode'] as String),
      isFavorite: json['isFavorite'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Document &&
            other.id == id &&
            other.originalImagePath == originalImagePath &&
            other.editedImagePath == editedImagePath &&
            other.title == title &&
            other.ocrText == ocrText &&
            other.colorMode == colorMode &&
            other.isFavorite == isFavorite &&
            other.createdAt == createdAt &&
            other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        originalImagePath,
        editedImagePath,
        title,
        ocrText,
        colorMode,
        isFavorite,
        createdAt,
        updatedAt,
      );
}
