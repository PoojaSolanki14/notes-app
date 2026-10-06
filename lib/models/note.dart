import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// A single note belonging to one user.
class Note extends Equatable {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    this.colorIndex = 0,
    this.pinned = false,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String body;

  /// Index into `NotePalette.swatches`.
  final int colorIndex;
  final bool pinned;

  /// Null for the brief moment between a local write and the server
  /// resolving `FieldValue.serverTimestamp()`.
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isEmpty => title.trim().isEmpty && body.trim().isEmpty;

  /// Title to show on the card when the user never typed one.
  String get displayTitle {
    if (title.trim().isNotEmpty) return title.trim();
    final firstLine = body.trim().split('\n').first.trim();
    return firstLine.isEmpty ? 'Untitled note' : firstLine;
  }

  /// True when [query] appears in the title or body, case-insensitively.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) || body.toLowerCase().contains(q);
  }

  factory Note.fromMap(String id, Map<String, dynamic> data) {
    return Note(
      id: id,
      title: (data['title'] as String?) ?? '',
      body: (data['body'] as String?) ?? '',
      colorIndex: (data['color'] as num?)?.toInt() ?? 0,
      pinned: (data['pinned'] as bool?) ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  factory Note.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Note.fromMap(doc.id, doc.data() ?? const {});

  Note copyWith({
    String? id,
    String? title,
    String? body,
    int? colorIndex,
    bool? pinned,
    DateTime? updatedAt,
  }) => Note(
    id: id ?? this.id,
    title: title ?? this.title,
    body: body ?? this.body,
    colorIndex: colorIndex ?? this.colorIndex,
    pinned: pinned ?? this.pinned,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    body,
    colorIndex,
    pinned,
    createdAt,
    updatedAt,
  ];
}
