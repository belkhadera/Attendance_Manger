import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/classroom.dart';
import '../models/attendance_session.dart';
import '../providers/classrooms_provider.dart';

class HistoryScreen extends StatelessWidget {
  final String classroomId;
  const HistoryScreen({super.key, required this.classroomId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassroomsProvider>();
    final classroom = provider.getById(classroomId);

    if (classroom == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('History')),
        body: const Center(child: Text('Classroom not found')),
      );
    }

    final theme = Theme.of(context);
    final sessions = classroom.sessions.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Attendance History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(classroom.name, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
      body: sessions.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: theme.colorScheme.outline.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  const Text('No attendance history yet.'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sessions.length,
              itemBuilder: (context, index) {
                final session = sessions[index];
                return _buildSessionCard(context, session, classroom);
              },
            ),
    );
  }

  Widget _buildSessionCard(BuildContext context, AttendanceSession session, Classroom classroom) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dateStr = DateFormat('EEEE, MMM d, yyyy').format(session.date);
    final timeStr = DateFormat('HH:mm').format(session.date);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: colorScheme.surfaceVariant.withOpacity(0.3),
      child: ExpansionTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          dateStr,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${session.slotName} • $timeStr'),
        leading: CircleAvatar(
          backgroundColor: colorScheme.primaryContainer,
          child: Text(
            session.attendancePercentage.toStringAsFixed(0),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${session.presentCount}/${session.totalStudents}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Text('Present', style: TextStyle(fontSize: 10)),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                const SizedBox(height: 8),
                const Text(
                  'Students Presence:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: classroom.students.map((student) {
                    final isPresent = session.presentStudentIds.contains(student.id);
                    return Chip(
                      avatar: CircleAvatar(
                        backgroundColor: isPresent ? Colors.green : Colors.red,
                        child: Icon(
                          isPresent ? Icons.check : Icons.close,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                      label: Text(student.name),
                      backgroundColor: isPresent 
                          ? Colors.green.withOpacity(0.1) 
                          : Colors.red.withOpacity(0.1),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1);
  }
}
