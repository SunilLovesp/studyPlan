import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../widgets/responsive_page_header.dart';

import '../theme/app_theme.dart';
import '../widgets/min_height_scroll.dart';
import '../widgets/dialog_helpers.dart';

class StudyNote {
  StudyNote({
    required this.title,
    required this.subject,
    required this.content,
    required this.resources,
    required this.attachments,
    required this.updatedAt,
  });
  String title;
  String subject;
  String content;
  String resources;
  List<String> attachments;
  DateTime updatedAt;
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final searchController = TextEditingController();
  String subjectFilter = 'All subjects';
  StudyNote? selected;
  final notes = <StudyNote>[
    StudyNote(
      title: 'Integration techniques',
      subject: 'Calculus II',
      content: 'Integration by parts is useful for products of functions. The formula is the integral of u dv equals uv minus the integral of v du. Choose u to simplify when differentiated. Trigonometric substitution can help with radicals.',
      resources: 'https://openstax.org/books/calculus-volume-2',
      attachments: [],
      updatedAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    StudyNote(
      title: 'Trade routes & empires',
      subject: 'World History',
      content: 'Trade routes connected distant societies and encouraged exchange of goods, languages, and ideas. The Silk Road linked East Asia with the Mediterranean. Maritime networks moved spices and textiles across the Indian Ocean.',
      resources: '',
      attachments: ['chapter-8-reading.pdf'],
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<String> get _subjects => [
    'All subjects',
    ...{for (final note in notes) note.subject}.toList()..sort(),
  ];
  List<StudyNote> get _filteredNotes => notes.where((note) {
    final query = searchController.text.toLowerCase().trim();
    final matchesSubject =
        subjectFilter == 'All subjects' || note.subject == subjectFilter;
    final matchesSearch =
        query.isEmpty ||
        '${note.title} ${note.subject} ${note.content} ${note.resources} ${note.attachments.join(' ')}'
            .toLowerCase()
            .contains(query);
    return matchesSubject && matchesSearch;
  }).toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  @override
  Widget build(BuildContext context) => MinHeightScroll(
    minHeight: 560,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(),
        const SizedBox(height: 18),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 700) return _mobileContent();
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: 340, child: _noteList()),
                  const SizedBox(width: 16),
                  Expanded(child: _detailPane()),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );

  Widget _header() => ResponsivePageHeader(
    title: 'Notes & resources',
    subtitle: 'Your class notes and learning materials in one place.',
    action: FilledButton.icon(
      onPressed: () => _editNote(),
      icon: const Icon(Icons.add, size: 17),
      label: const Text('New note'),
    ),
  );

  Widget _mobileContent() => Column(
    children: [
      if (selected == null)
        Expanded(child: _noteList())
      else
        Expanded(child: _detailPane()),
    ],
  );

  Widget _noteList() => Container(
    padding: const EdgeInsets.all(14),
    decoration: _cardDecoration(),
    child: Column(
      children: [
        TextField(
          controller: searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search, size: 19),
            hintText: 'Search notes, links, files',
            suffixIcon: searchController.text.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      searchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close),
                  ),
            filled: true,
            fillColor: const Color(0xFFFAFBF8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: subjectFilter,
          decoration: const InputDecoration(
            labelText: 'Subject',
            isDense: true,
          ),
          items: _subjects
              .map(
                (subject) =>
                    DropdownMenuItem(value: subject, child: Text(subject)),
              )
              .toList(),
          onChanged: (value) =>
              setState(() => subjectFilter = value ?? subjectFilter),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: _filteredNotes.isEmpty
              ? const Center(
                  child: Text(
                    'No matching notes.',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                )
              : ListView.builder(
                  itemCount: _filteredNotes.length,
                  itemBuilder: (context, index) =>
                      _noteListItem(_filteredNotes[index]),
                ),
        ),
      ],
    ),
  );

  Widget _noteListItem(StudyNote note) => InkWell(
    onTap: () => setState(() => selected = note),
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: selected == note
            ? const Color(0xFFEAF4EF)
            : const Color(0xFFFAFBF8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            note.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ink,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            note.subject,
            style: const TextStyle(
              color: green,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            note.content,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: muted, fontSize: 10, height: 1.4),
          ),
          if (note.attachments.isNotEmpty || note.resources.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  if (note.attachments.isNotEmpty)
                    const Icon(Icons.attach_file, size: 12, color: muted),
                  if (note.resources.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.only(left: 6),
                      child: Icon(Icons.link, size: 12, color: muted),
                    ),
                  const SizedBox(width: 3),
                  Text(
                    '${note.attachments.length + (note.resources.isEmpty ? 0 : 1)} resource${note.attachments.length + (note.resources.isEmpty ? 0 : 1) == 1 ? '' : 's'}',
                    style: const TextStyle(color: muted, fontSize: 9),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );

  Widget _detailPane() {
    final note = selected;
    if (note == null) {
      return Container(
        decoration: _cardDecoration(),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_book_outlined, color: green, size: 30),
              SizedBox(height: 10),
              Text(
                'Select a note to read',
                style: TextStyle(color: muted, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: _cardDecoration(),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (MediaQuery.sizeOf(context).width < 700)
                  IconButton(
                    onPressed: () => setState(() => selected = null),
                    icon: const Icon(Icons.arrow_back, color: muted),
                    tooltip: 'Back to notes',
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.subject.toUpperCase(),
                        style: const TextStyle(
                          color: green,
                          fontSize: 10,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        note.title,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit note',
                  onPressed: () => _editNote(existing: note),
                  icon: const Icon(Icons.edit_outlined, color: muted),
                ),
                IconButton(
                  tooltip: 'Delete note',
                  onPressed: () => _deleteNote(note),
                  icon: const Icon(Icons.delete_outline, color: muted),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              'Updated ${_dateLabel(note.updatedAt)}',
              style: const TextStyle(color: muted, fontSize: 10),
            ),
            const Divider(height: 26),
            Text(
              note.content.isEmpty ? 'This note is empty.' : note.content,
              style: const TextStyle(color: ink, fontSize: 13, height: 1.7),
            ),
            const SizedBox(height: 18),
            FilledButton.tonalIcon(
              onPressed: () => _summarize(note),
              icon: const Icon(Icons.auto_awesome, size: 16),
              label: const Text('Summarize note'),
            ),
            const SizedBox(height: 18),
            if (note.resources.isNotEmpty) ...[
              const Text(
                'Learning links',
                style: TextStyle(
                  color: ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              ...note.resources
                  .split('\n')
                  .where((link) => link.trim().isNotEmpty)
                  .map(
                    (link) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: const Icon(Icons.link, color: green, size: 17),
                      title: Text(
                        link,
                        style: const TextStyle(color: green, fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
            ],
            if (note.attachments.isNotEmpty) ...[
              const Text(
                'Attachments',
                style: TextStyle(
                  color: ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              ...note.attachments.map(
                (file) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: const Icon(
                    Icons.description_outlined,
                    color: green,
                    size: 18,
                  ),
                  title: Text(
                    file,
                    style: const TextStyle(color: ink, fontSize: 11),
                  ),
                  trailing: IconButton(
                    onPressed: () =>
                        setState(() => note.attachments.remove(file)),
                    icon: const Icon(Icons.close, size: 16),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _editNote({StudyNote? existing}) async {
    final title = TextEditingController(text: existing?.title ?? '');
    final subject = TextEditingController(text: existing?.subject ?? '');
    final content = TextEditingController(text: existing?.content ?? '');
    final resources = TextEditingController(text: existing?.resources ?? '');
    final attachments = [...?existing?.attachments];
    final note = await showDialog<StudyNote>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: Text(existing == null ? 'Create note' : 'Edit note'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: title,
                    autofocus: true,
                    decoration: const InputDecoration(labelText: 'Note title'),
                  ),
                  TextField(
                    controller: subject,
                    decoration: const InputDecoration(labelText: 'Subject'),
                  ),
                  TextField(
                    controller: content,
                    minLines: 5,
                    maxLines: 12,
                    decoration: const InputDecoration(
                      labelText: 'Notes',
                      alignLabelWithHint: true,
                      hintText: 'Write or paste your class notes here',
                    ),
                  ),
                  TextField(
                    controller: resources,
                    minLines: 1,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Learning links',
                      hintText: 'One URL per line',
                    ),
                  ),
                  const SizedBox(height: 9),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await FilePicker.pickFiles(
                          type: FileType.custom,
                          allowedExtensions: [
                            'pdf',
                            'doc',
                            'docx',
                            'ppt',
                            'pptx',
                            'txt',
                            'rtf',
                          ],
                        );
                        if (picked.isNotEmpty) {
                          refresh(() {
                            attachments.addAll(
                              picked
                                  .map((file) => file.name)
                                  .where((name) => !attachments.contains(name)),
                            );
                          });
                        }
                      },
                      icon: const Icon(Icons.upload_file_outlined),
                      label: const Text('Upload PDFs or documents'),
                    ),
                  ),
                  ...attachments.map(
                    (file) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.attach_file, size: 16),
                      title: Text(file, style: const TextStyle(fontSize: 10)),
                      trailing: IconButton(
                        onPressed: () =>
                            refresh(() => attachments.remove(file)),
                        icon: const Icon(Icons.close, size: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (title.text.trim().isEmpty || subject.text.trim().isEmpty) {
                  return;
                }
                Navigator.pop(
                  dialogContext,
                  StudyNote(
                    title: title.text.trim(),
                    subject: subject.text.trim(),
                    content: content.text.trim(),
                    resources: resources.text.trim(),
                    attachments: attachments,
                    updatedAt: DateTime.now(),
                  ),
                );
              },
              child: Text(existing == null ? 'Create note' : 'Save changes'),
            ),
          ],
        ),
      ),
    );
    disposeAfterDialog([title, subject, content, resources]);
    if (note != null && mounted) {
      setState(() {
        if (existing == null) {
          notes.add(note);
        } else {
          existing.title = note.title;
          existing.subject = note.subject;
          existing.content = note.content;
          existing.resources = note.resources;
          existing.attachments = note.attachments;
          existing.updatedAt = note.updatedAt;
        }
        selected = note;
      });
    }
  }

  Future<void> _deleteNote(StudyNote note) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete note?'),
        content: Text('“${note.title}” will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      setState(() {
        notes.remove(note);
        if (selected == note) selected = null;
      });
    }
  }

  Future<void> _summarize(StudyNote note) async {
    final sentences = note.content
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((sentence) => sentence.trim().isNotEmpty)
        .toList();
    final summary = sentences.take(3).join(' ');
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Note summary'),
        content: Text(
          summary.isEmpty
              ? 'Add note text before creating a summary.'
              : summary,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  String _dateLabel(DateTime date) => '${date.day}/${date.month}/${date.year}';
  BoxDecoration _cardDecoration() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: const Color(0xFFEDEFEB)),
  );
}
