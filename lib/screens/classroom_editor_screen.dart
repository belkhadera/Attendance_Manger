import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/classrooms_provider.dart';
import '../services/excel_service.dart';

class ClassroomEditorScreen extends StatefulWidget {
  final String classroomId;
  const ClassroomEditorScreen({super.key, required this.classroomId});

  @override
  State<ClassroomEditorScreen> createState() => _ClassroomEditorScreenState();
}

class _ClassroomEditorScreenState extends State<ClassroomEditorScreen> {
  final _nameController = TextEditingController();

  Future<void> _importExcel(ClassroomsProvider provider) async {
    final confirmed = await _showConfirmDialog(
      context,
      'Import Students',
      'Do you want to import students from an Excel file?',
      Icons.file_upload_outlined,
      Colors.blue,
    );

    if (confirmed != true) return;

    final names = await ExcelService.pickAndParseStudents();
    if (names.isNotEmpty) {
      for (final name in names) {
        provider.addStudent(widget.classroomId, name);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Imported ${names.length} students'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<bool?> _showConfirmDialog(
    BuildContext context,
    String title,
    String content,
    IconData icon,
    Color color,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: Icon(icon, size: 48, color: color),
        title: Text(title),
        content: Text(content, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: color,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassroomsProvider>();
    final classroom = provider.getById(widget.classroomId);

    if (classroom == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Classroom not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Manage ${classroom.name}'),
        actions: [
          IconButton(
            tooltip: 'Import students from Excel',
            onPressed: () => _importExcel(provider),
            icon: const Icon(Icons.file_upload_outlined),
          ),
          IconButton(
            tooltip: 'Delete classroom',
            onPressed: () async {
              final confirmed = await _showConfirmDialog(
                context,
                'Delete Classroom?',
                'This will permanently remove all students and attendance history for ${classroom.name}.',
                Icons.delete_forever_outlined,
                Theme.of(context).colorScheme.error,
              );
              if (confirmed == true && mounted) {
                provider.deleteClassroom(classroom.id);
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Add student name',
                hintText: 'Enter student name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: IconButton(
                  onPressed: () async {
                    final name = _nameController.text.trim();
                    if (name.isNotEmpty) {
                      final confirmed = await _showConfirmDialog(
                        context,
                        'Add Student',
                        'Add "$name" to this classroom?',
                        Icons.person_add_outlined,
                        Theme.of(context).colorScheme.primary,
                      );
                      if (confirmed == true && mounted) {
                        provider.addStudent(widget.classroomId, name);
                        _nameController.clear();
                      }
                    }
                  },
                  icon: const Icon(Icons.add_circle),
                ),
              ),
              onSubmitted: (v) async {
                final name = v.trim();
                if (name.isNotEmpty) {
                  final confirmed = await _showConfirmDialog(
                    context,
                    'Add Student',
                    'Add "$name" to this classroom?',
                    Icons.person_add_outlined,
                    Theme.of(context).colorScheme.primary,
                  );
                  if (confirmed == true && mounted) {
                    provider.addStudent(widget.classroomId, name);
                    _nameController.clear();
                  }
                }
              },
            ),
          ),
          const Divider(),
          Expanded(
            child: classroom.students.isEmpty
                ? const Center(child: Text('No students yet'))
                : ListView.builder(
                    itemCount: classroom.students.length,
                    itemBuilder: (context, index) {
                      final s = classroom.students[index];
                      return ListTile(
                        leading: CircleAvatar(child: Text(s.name[0])),
                        title: Text(s.name),
                        trailing: IconButton(
                          onPressed: () async {
                            final confirmed = await _showConfirmDialog(
                              context,
                              'Remove Student',
                              'Are you sure you want to remove ${s.name}?',
                              Icons.person_remove_outlined,
                              Theme.of(context).colorScheme.error,
                            );
                            if (confirmed == true && mounted) {
                              provider.removeStudent(classroom.id, s.id);
                            }
                          },
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
