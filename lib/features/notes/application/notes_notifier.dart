import 'package:flutter_riverpod/legacy.dart';
import '../data/note_model.dart';

class NotesNotifier extends StateNotifier<List<SessionNote>> {
  NotesNotifier() : super([]);

  void addNote({required String patientId, required String content}) {
    final note = SessionNote(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      patientId: patientId,
      content: content.trim(),
      createdAt: DateTime.now(),
    );
    state = [note, ...state];
  }

  List<SessionNote> notesForPatient(String patientId) {
    return state.where((n) => n.patientId == patientId).toList();
  }
}

final notesProvider = StateNotifierProvider<NotesNotifier, List<SessionNote>>((ref) {
  return NotesNotifier();
});