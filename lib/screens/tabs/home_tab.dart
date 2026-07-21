import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/classrooms_provider.dart';
import '../../widgets/classroom_card.dart';
import '../classroom_detail_screen.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassroomsProvider>();
    final classrooms = provider.classrooms;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Dashboard calculations
    final totalClassrooms = classrooms.length;
    final totalStudents = classrooms.fold<int>(
      0,
      (sum, c) => sum + c.students.length,
    );
    final avgAttendance = classrooms.isEmpty
        ? 0.0
        : classrooms.fold<double>(
                0,
                (sum, c) => sum + c.averageAttendanceRate,
              ) /
              totalClassrooms;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text(
              'Dashboard',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                onPressed: () {}, // Future: Notifications/Sync
                icon: const Icon(Icons.notifications_none_outlined),
              ),
              const SizedBox(width: 8),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  // Dashboard Summary Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          context,
                          'Classes',
                          totalClassrooms.toString(),
                          Icons.school_outlined,
                          colorScheme.primaryContainer,
                          colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSummaryCard(
                          context,
                          'Students',
                          totalStudents.toString(),
                          Icons.people_outline,
                          colorScheme.secondaryContainer,
                          colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),

                  const SizedBox(height: 12),

                  _buildSummaryCard(
                    context,
                    'Average Attendance',
                    '${avgAttendance.toStringAsFixed(1)}%',
                    Icons.auto_graph_outlined,
                    colorScheme.tertiaryContainer,
                    colorScheme.onTertiaryContainer,
                    isWide: true,
                  ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),

                  const SizedBox(height: 32),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Your Classrooms',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          // Could switch to Add tab
                        },
                        child: const Text('See All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          if (classrooms.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.school_outlined,
                      size: 80,
                      color: colorScheme.outline.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No classrooms yet',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colorScheme.outline,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: () {
                        // Switch to Add tab logic?
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Create Classroom'),
                    ),
                  ],
                ).animate().scale(),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final classroom = classrooms[index];
                  return ClassroomCard(
                    classroom: classroom,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ClassroomDetailScreen(classroomId: classroom.id),
                      ),
                    ),
                  );
                }, childCount: classrooms.length),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color bgColor,
    Color textColor, {
    bool isWide = false,
  }) {
    final theme = Theme.of(context);
    return Container(
      width: isWide ? double.infinity : null,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: textColor, size: 24),
              if (isWide)
                Icon(
                  Icons.trending_up,
                  color: textColor.withOpacity(0.5),
                  size: 20,
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: textColor.withOpacity(0.8),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
