import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/secure_notes_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/note_card.dart';
import 'add_edit_note_screen.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  List<Note> _allNotes = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() => _allNotes = SecureNotesStorage.getAllNotes());
  }

  List<Note> get _filteredNotes {
    if (_searchQuery.trim().isEmpty) return _allNotes;
    final query = _searchQuery.toLowerCase();
    return _allNotes.where((note) {
      return note.title.toLowerCase().contains(query) ||
          note.content.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _addNote() async {
    final newNote = await Navigator.of(context).push<Note>(
      MaterialPageRoute(builder: (_) => const AddEditNoteScreen()),
    );
    if (newNote == null) return;

    await SecureNotesStorage.saveNote(newNote);
    _refresh();
  }

  Future<void> _editNote(Note note) async {
    final edited = await Navigator.of(context).push<Note>(
      MaterialPageRoute(builder: (_) => AddEditNoteScreen(note: note)),
    );
    if (edited == null) return;

    await SecureNotesStorage.saveNote(edited);
    _refresh();
  }

  Future<void> _deleteNote(Note note) async {
    await SecureNotesStorage.deleteNote(note.id);
    _refresh();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${note.title}" deleted'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.surface,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notes = _filteredNotes;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.25)),
                    ),
                    child: const Icon(Icons.lock_outline,
                        color: AppColors.gold, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Secure Notes', style: theme.textTheme.headlineSmall),
                        Text(
                          '${_allNotes.length} note${_allNotes.length == 1 ? '' : 's'} · AES-256 encrypted',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (value) => setState(() => _searchQuery = value),
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search notes...',
                  hintStyle: const TextStyle(color: AppColors.textMuted),
                  prefixIcon:
                      const Icon(Icons.search, color: AppColors.textMuted),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: notes.isEmpty
                    ? _EmptyState(hasSearch: _searchQuery.isNotEmpty)
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          // Responsive layout: a single scrolling column
                          // on phone-width screens, a multi-column grid
                          // once there's enough width (tablet / desktop /
                          // resized web window) to make better use of
                          // the space.
                          final isWide = constraints.maxWidth > 640;

                          if (!isWide) {
                            return ListView.separated(
                              padding: const EdgeInsets.only(bottom: 100),
                              itemCount: notes.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final note = notes[index];
                                return NoteCard(
                                  note: note,
                                  onTap: () => _editNote(note),
                                  onDelete: () => _deleteNote(note),
                                );
                              },
                            );
                          }

                          final columns = constraints.maxWidth > 1000 ? 3 : 2;
                          return GridView.builder(
                            padding: const EdgeInsets.only(bottom: 100),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 1.3,
                            ),
                            itemCount: notes.length,
                            itemBuilder: (context, index) {
                              final note = notes[index];
                              return NoteCard(
                                note: note,
                                onTap: () => _editNote(note),
                                onDelete: () => _deleteNote(note),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNote,
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.background,
        icon: const Icon(Icons.add),
        label: const Text('New Note'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasSearch;

  const _EmptyState({required this.hasSearch});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasSearch ? Icons.search_off_rounded : Icons.lock_outline,
            size: 48,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 12),
          Text(
            hasSearch
                ? 'No notes match your search.'
                : 'No notes yet.\nTap "New Note" to create your first one.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
