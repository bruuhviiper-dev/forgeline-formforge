class FilledForm {
  final String id;
  final String originalPath;
  final String originalName;
  final String? savedPath;
  final DateTime createdAt;
  final DateTime? savedAt;
  final int pageCount;

  const FilledForm({
    required this.id,
    required this.originalPath,
    required this.originalName,
    this.savedPath,
    required this.createdAt,
    this.savedAt,
    required this.pageCount,
  });

  bool get isSaved => savedPath != null;

  Map<String, dynamic> toMap() => {
    'id': id,
    'originalPath': originalPath,
    'originalName': originalName,
    'savedPath': savedPath,
    'createdAt': createdAt.toIso8601String(),
    'savedAt': savedAt?.toIso8601String(),
    'pageCount': pageCount,
  };

  factory FilledForm.fromMap(Map<String, dynamic> m) => FilledForm(
    id: m['id'] as String,
    originalPath: m['originalPath'] as String,
    originalName: m['originalName'] as String,
    savedPath: m['savedPath'] as String?,
    createdAt: DateTime.parse(m['createdAt'] as String),
    savedAt: m['savedAt'] != null ? DateTime.parse(m['savedAt'] as String) : null,
    pageCount: m['pageCount'] as int,
  );

  FilledForm copyWith({String? savedPath, DateTime? savedAt}) => FilledForm(
    id: id,
    originalPath: originalPath,
    originalName: originalName,
    savedPath: savedPath ?? this.savedPath,
    createdAt: createdAt,
    savedAt: savedAt ?? this.savedAt,
    pageCount: pageCount,
  );
}
