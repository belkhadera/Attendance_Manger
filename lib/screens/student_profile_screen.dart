import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/classroom.dart';
import '../models/student.dart';
import '../models/attendance_session.dart';
import '../providers/classrooms_provider.dart';

class StudentProfileScreen extends StatelessWidget {
  final String classroomId;
  final String studentId;

  const StudentProfileScreen({
    super.key,
    required this.classroomId,
    required this.studentId,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassroomsProvider>();
    final classroom = provider.getById(classroomId);

    if (classroom == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Student Profile')),
        body: const Center(child: Text('Classroom not found')),
      );
    }

    final student = classroom.students.firstWhere(
      (s) => s.id == studentId,
      orElse: () => Student(id: '', name: 'Unknown'),
    );

    if (student.id.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Student Profile')),
        body: const Center(child: Text('Student not found')),
      );
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Filter sessions where this student was present
    final studentSessions = classroom.sessions.where((session) {
      return session.presentStudentIds.contains(student.id);
    }).toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Student Image or Placeholder
                  student.imagePath != null &&
                          File(student.imagePath!).existsSync()
                      ? Image.file(File(student.imagePath!), fit: BoxFit.cover)
                      : Container(
                          color: colorScheme.primaryContainer,
                          child: Icon(
                            Icons.person,
                            size: 100,
                            color: colorScheme.onPrimaryContainer.withOpacity(
                              0.5,
                            ),
                          ),
                        ),
                  // Gradient Overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                  // Student Name and Info
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 80,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student.name,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Overall Attendance: ${student.attendancePercentage.toStringAsFixed(1)}%',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Edit Image Button
                  Positioned(
                    bottom: 20,
                    right: 20,
                    child: FloatingActionButton.small(
                      heroTag: 'edit_image',
                      onPressed: () => _pickImage(context, provider),
                      child: const Icon(Icons.edit_outlined),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Section
                  Row(
                    children: [
                      _buildStatCard(
                        context,
                        'Present',
                        student.presentCount.toString(),
                        Icons.check_circle_outline,
                        Colors.green,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        context,
                        'Absent',
                        student.absentCount.toString(),
                        Icons.cancel_outlined,
                        Colors.red,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        context,
                        'Total',
                        student.totalSessions.toString(),
                        Icons.event_note_outlined,
                        colorScheme.primary,
                      ),
                    ],
                  ).animate().fadeIn().slideY(begin: 0.1),
                  const SizedBox(height: 32),

                  Text(
                    'Recent Sessions',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Sessions List
                  classroom.sessions.isEmpty
                      ? const Center(child: Text('No sessions recorded yet.'))
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: classroom.sessions.length,
                          itemBuilder: (context, index) {
                            final session = classroom.sessions.reversed
                                .toList()[index];
                            final isPresent = session.presentStudentIds
                                .contains(student.id);

                            return _buildSessionTile(
                              context,
                              session,
                              isPresent,
                            );
                          },
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(
    BuildContext context,
    ClassroomsProvider provider,
  ) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );

    if (result != null && result.files.single.path != null) {
      await provider.updateStudentImage(
        classroomId,
        studentId,
        result.files.single.path,
      );
    }
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: color.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionTile(
    BuildContext context,
    AttendanceSession session,
    bool isPresent,
  ) {
    final theme = Theme.of(context);
    final dateStr = DateFormat('MMM d, yyyy').format(session.date);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isPresent
            ? Colors.green.withOpacity(0.05)
            : Colors.red.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPresent
              ? Colors.green.withOpacity(0.1)
              : Colors.red.withOpacity(0.1),
        ),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isPresent ? Colors.green : Colors.red,
          child: Icon(
            isPresent ? Icons.check : Icons.close,
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          dateStr,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(session.slotName),
        trailing: Text(
          isPresent ? 'Present' : 'Absent',
          style: TextStyle(
            color: isPresent ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ).animate().fadeIn(delay: 50.ms).slideX(begin: 0.05);
  }
}
