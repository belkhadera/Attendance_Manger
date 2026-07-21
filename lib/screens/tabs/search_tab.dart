import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/classrooms_provider.dart';
import '../classroom_detail_screen.dart';

class SearchTab extends StatefulWidget {
  const SearchTab({super.key});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassroomsProvider>();
    final classResults = provider.searchClassrooms(_query);
    final studentResults = provider.searchStudents(_query);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text(
              'Search',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SearchBar(
                elevation: WidgetStateProperty.all(0),
                backgroundColor: WidgetStateProperty.all(
                  colorScheme.surfaceVariant.withOpacity(0.3),
                ),
                hintText: 'Search classrooms or students...',
                padding: const WidgetStatePropertyAll<EdgeInsets>(
                  EdgeInsets.symmetric(horizontal: 16.0),
                ),
                onChanged: (v) => setState(() => _query = v),
                leading: const Icon(Icons.search),
              ).animate().fadeIn().slideY(begin: 0.1),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
          if (_query.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 64,
                      color: colorScheme.outline.withOpacity(0.3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Type to search...',
                      style: TextStyle(color: colorScheme.outline),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            if (classResults.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: Text(
                    'Classrooms',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final c = classResults[index];
                    return ListTile(
                      leading: const Icon(Icons.school_outlined),
                      title: Text(c.name),
                      subtitle: Text('${c.students.length} students'),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ClassroomDetailScreen(classroomId: c.id),
                        ),
                      ),
                    );
                  }, childCount: classResults.length),
                ),
              ),
            ],
            if (studentResults.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: Text(
                    'Students',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final res = studentResults[index];
                    final classroom = res.$1;
                    final student = res.$2;
                    return ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: Text(student.name),
                      subtitle: Text('In ${classroom.name}'),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ClassroomDetailScreen(classroomId: classroom.id),
                        ),
                      ),
                    );
                  }, childCount: studentResults.length),
                ),
              ),
            ],
            if (classResults.isEmpty && studentResults.isEmpty)
              const SliverFillRemaining(
                child: Center(child: Text('No results found.')),
              ),
          ],
        ],
      ),
    );
  }
}
