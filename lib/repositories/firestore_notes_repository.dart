import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/note.dart';
import 'notes_repository.dart';

/// Stores notes at `users/{uid}/notes/{noteId}`.
///
/// Keeping notes in a subcollection under the owner makes the security rule a
/// single uid comparison and keeps the list query index-free.
class FirestoreNotesRepository implements NotesRepository {
  FirestoreNotesRepository({required this.uid, FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final String uid;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _notes =>
      _db.collection('users').doc(uid).collection('notes');

  @override
  bool get isPersistent => true;

  @override
  Stream<List<Note>> watchNotes() => _notes
      .orderBy('updatedAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map(Note.fromDoc).toList());

  @override
  Future<String> addNote({
    required String title,
    required String body,
    int colorIndex = 0,
    bool pinned = false,
  }) async {
    final doc = await _notes.add({
      'title': title.trim(),
      'body': body.trim(),
      'color': colorIndex,
      'pinned': pinned,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  @override
  Future<void> updateNote({
    required String id,
    String? title,
    String? body,
    int? colorIndex,
    bool? pinned,
  }) {
    final data = <String, Object?>{
      if (title != null) 'title': title.trim(),
      if (body != null) 'body': body.trim(),
      'color': ?colorIndex,
      'pinned': ?pinned,
    };
    if (data.isEmpty) return Future.value();
    // Only a text edit counts as "updating" the note for ordering purposes.
    if (title != null || body != null) {
      data['updatedAt'] = FieldValue.serverTimestamp();
    }
    return _notes.doc(id).update(data);
  }

  @override
  Future<void> deleteNote(String id) => _notes.doc(id).delete();

  @override
  Future<void> restoreNotes(List<Note> notes) {
    final batch = _db.batch();
    for (final note in notes) {
      batch.set(_notes.doc(note.id), {
        'title': note.title,
        'body': note.body,
        'color': note.colorIndex,
        'pinned': note.pinned,
        'createdAt': note.createdAt == null
            ? FieldValue.serverTimestamp()
            : Timestamp.fromDate(note.createdAt!),
        'updatedAt': note.updatedAt == null
            ? FieldValue.serverTimestamp()
            : Timestamp.fromDate(note.updatedAt!),
      });
    }
    return batch.commit();
  }

  @override
  void dispose() {}
}
