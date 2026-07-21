import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:io';
import '../models/classroom.dart';
import '../models/student.dart';
import '../models/time_slot.dart';
import '../providers/classrooms_provider.dart';
import 'history_screen.dart';
import 'student_profile_screen.dart';

class ClassroomDetailScreen extends StatefulWidget {
  final String classroomId;
  const ClassroomDetailScreen({super.key, required this.classroomId});

  @override
  State<ClassroomDetailScreen> createState() => _ClassroomDetailScreenState();
}

class _ClassroomDetailScreenState extends State<ClassroomDetailScreen> {
  final Map<String, bool> _presentMap = {};
  bool _selectAll = true;
  int? _selectedSlotId;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectAll = true;
    _setInitialSlot();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setInitialSlot() {
    final slots = TimeSlot.defaultSlots;
    for (var slot in slots) {
      if (slot.isActive()) {
        _selectedSlotId = slot.id;
        break;
      }
    }
    // If none are active, we do not select any slot.
    // The user should not be able to mark attendance for upcoming or finished slots.
    if (_selectedSlotId != null) {
      // Check if it's still active. If not, reset.
      final activeSlot = slots.firstWhere((s) => s.id == _selectedSlotId);
      if (!activeSlot.isActive()) {
        _selectedSlotId = null;
      }
    }
  }

  void _toggleAll(Classroom c, bool value) {
    setState(() {
      _selectAll = value;
      _presentMap.clear();
      for (var s in c.students) {
        _presentMap[s.id] = value;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassroomsProvider>();
    final classroom = provider.getById(widget.classroomId);
    if (classroom == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Classroom')),
        body: const Center(child: Text('Classroom not found')),
      );
    }
    _ensureMapInitialized(classroom);

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final best = classroom.bestAttendanceStudent;
    final slots = TimeSlot.defaultSlots;

    final filteredStudents = classroom.students.where((s) {
      return s.name.toLowerCase().contains(_searchQuery);
    }).toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: Text(
              classroom.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                tooltip: 'Attendance History',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          HistoryScreen(classroomId: classroom.id),
                    ),
                  );
                },
                icon: const Icon(Icons.history),
              ),
              IconButton(
                tooltip: 'Select all present',
                onPressed: () => _toggleAll(classroom, true),
                icon: const Icon(Icons.check_circle_outline),
              ),
              IconButton(
                tooltip: 'Select none',
                onPressed: () => _toggleAll(classroom, false),
                icon: const Icon(Icons.radio_button_unchecked),
              ),
              const SizedBox(width: 8),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                children: [
                  // Class Stats Dashboard
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStat(
                          context,
                          'Sessions',
                          classroom.totalSessions.toString(),
                          Icons.event,
                        ),
                        _buildStat(
                          context,
                          'Avg Rate',
                          '${classroom.averageAttendanceRate.toStringAsFixed(0)}%',
                          Icons.percent,
                        ),
                        if (best != null)
                          _buildStat(
                            context,
                            'Top Student',
                            best.name,
                            Icons.emoji_events_outlined,
                          ),
                      ],
                    ),
                  ).animate().fadeIn().slideY(begin: 0.1),
                  const SizedBox(height: 24),

                  // Time Slots Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select Time Slot',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${TimeOfDay.fromDateTime(DateTime.now()).format(context)} (Now)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: slots.map((slot) {
                        final isFinished = slot.isFinished();
                        final isActive = slot.isActive();
                        final isUpcoming = slot.isUpcoming();
                        final isSelected = _selectedSlotId == slot.id;

                        Color? labelColor;
                        String statusLabel = '';
                        if (isFinished) {
                          statusLabel = 'Done';
                          labelColor = Colors.grey;
                        } else if (isActive) {
                          statusLabel = 'Available Now';
                          labelColor = Colors.green;
                        } else if (isUpcoming) {
                          statusLabel = 'Upcoming';
                          labelColor = Colors.orange;
                        }

                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Column(
                              children: [
                                Text(slot.name),
                                Text(
                                  '${slot.startTime.format(context)} - ${slot.endTime.format(context)}',
                                  style: const TextStyle(fontSize: 10),
                                ),
                                if (statusLabel.isNotEmpty)
                                  Text(
                                    statusLabel,
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: labelColor,
                                      fontWeight: isActive
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                              ],
                            ),
                            selected: isSelected,
                            onSelected: !isActive
                                ? null
                                : (selected) {
                                    if (selected) {
                                      setState(() => _selectedSlotId = slot.id);
                                    } else {
                                      setState(() => _selectedSlotId = null);
                                    }
                                  },
                            selectedColor: colorScheme.primaryContainer,
                            backgroundColor: !isActive
                                ? colorScheme.surfaceVariant.withOpacity(0.3)
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ).animate().fadeIn(delay: 200.ms),

                  const SizedBox(height: 24),
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search student...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () => _searchController.clear(),
                            )
                          : null,
                      filled: true,
                      fillColor: colorScheme.surfaceVariant.withOpacity(0.3),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                    ),
                  ).animate().fadeIn(delay: 300.ms),

                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Text(
                        'Mark Attendance',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${_presentMap.values.where((v) => v).length} / ${classroom.students.length} Present',
                        style: theme.textTheme.bodySmall,
                      ),
                      if (_searchQuery.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Text(
                          '(${filteredStudents.length} Found)',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          filteredStudents.isEmpty
              ? SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _searchQuery.isEmpty
                              ? Icons.people_outline
                              : Icons.search_off,
                          size: 64,
                          color: colorScheme.outline.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isEmpty
                              ? 'No students in this classroom.'
                              : 'No students found matching "$_searchQuery"',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final s = filteredStudents[index];
                      final isPresent = _presentMap[s.id] ?? _selectAll;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: isPresent
                              ? colorScheme.primaryContainer.withOpacity(0.1)
                              : colorScheme.surfaceVariant.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isPresent
                                ? colorScheme.primary.withOpacity(0.3)
                                : Colors.transparent,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StudentProfileScreen(
                                  classroomId: classroom.id,
                                  studentId: s.id,
                                ),
                              ),
                            );
                          },
                          leading: CircleAvatar(
                            backgroundColor: isPresent
                                ? colorScheme.primary
                                : colorScheme.surfaceVariant,
                            foregroundColor: isPresent
                                ? colorScheme.onPrimary
                                : colorScheme.onSurfaceVariant,
                            backgroundImage:
                                s.imagePath != null &&
                                    File(s.imagePath!).existsSync()
                                ? FileImage(File(s.imagePath!))
                                : null,
                            child:
                                s.imagePath == null ||
                                    !File(s.imagePath!).existsSync()
                                ? Text(
                                    s.name.isNotEmpty
                                        ? s.name[0].toUpperCase()
                                        : '?',
                                  )
                                : null,
                          ),
                          title: Text(
                            s.name,
                            style: TextStyle(
                              fontWeight: isPresent
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          subtitle: Text(
                            '${s.attendancePercentage.toStringAsFixed(0)}% Overall',
                          ),
                          trailing: AnimatedContainer(
                            duration: 300.ms,
                            child: IconButton.filled(
                              onPressed: () => setState(
                                () => _presentMap[s.id] = !isPresent,
                              ),
                              icon: Icon(isPresent ? Icons.check : Icons.close),
                              style: IconButton.styleFrom(
                                backgroundColor: isPresent
                                    ? colorScheme.primary
                                    : colorScheme.error,
                              ),
                            ),
                          ),
                        ),
                      ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1);
                    }, childCount: filteredStudents.length),
                  ),
                ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _selectedSlotId == null
            ? null
            : () async {
                // Final safety check: ensure the slot is still active
                final currentSlot = slots.firstWhere(
                  (s) => s.id == _selectedSlotId,
                );
                if (!currentSlot.isActive()) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Time for this slot has passed. Session cannot be saved to history.',
                      ),
                    ),
                  );
                  setState(() => _selectedSlotId = null);
                  return;
                }

                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    icon: const Icon(
                      Icons.done_all,
                      size: 48,
                      color: Colors.green,
                    ),
                    title: const Text('Finish Session'),
                    content: Text(
                      'Are you sure you want to save attendance for Slot $_selectedSlotId?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Save Session'),
                      ),
                    ],
                  ),
                );

                if (confirmed != true) return;

                final messenger = ScaffoldMessenger.of(context);
                await provider.saveAttendance(
                  classroom.id,
                  _presentMap,
                  slotId: _selectedSlotId,
                );
                if (!mounted) return;

                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      'Attendance saved for Slot $_selectedSlotId!',
                    ),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: colorScheme.primary,
                  ),
                );

                setState(() {
                  _presentMap.clear();
                  _selectAll = true;
                });
              },
        icon: const Icon(Icons.done_all),
        label: Text(
          _selectedSlotId == null
              ? (slots.any((s) => s.isActive())
                    ? 'Select Active Slot'
                    : 'No Active Slot')
              : 'Finish Session',
        ),
        backgroundColor: _selectedSlotId == null
            ? colorScheme.surfaceVariant
            : null,
      ).animate().scale(delay: 500.ms),
    );
  }

  void _ensureMapInitialized(Classroom c) {
    if (_presentMap.isEmpty && c.students.isNotEmpty) {
      for (var s in c.students) {
        _presentMap[s.id] = _selectAll;
      }
    }
  }

  Widget _buildStat(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
  }
}
