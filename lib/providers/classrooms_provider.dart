import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/classroom.dart';
import '../models/student.dart';
import '../models/attendance_session.dart';
import '../models/time_slot.dart';
import '../services/hive_service.dart';

class ClassroomsProvider extends ChangeNotifier {
  late final Box<Classroom> _box;
  List<Classroom> _classrooms = [];

  List<Classroom> get classrooms => List.unmodifiable(_classrooms);

  Future<void> load() async {
    _box = HiveService.classroomsBox;
    _classrooms = _box.values.toList();
    _box.watch().listen((event) {
      _classrooms = _box.values.toList();
      notifyListeners();
    });
    notifyListeners();
  }

  String _genId() =>
      DateTime.now().microsecondsSinceEpoch.toString() +
      Random().nextInt(1 << 32).toString();

  Future<void> addClassroom(String name) async {
    final classroom = Classroom(id: _genId(), name: name);
    await _box.put(classroom.id, classroom);
    notifyListeners();
  }

  Classroom? getById(String id) => _box.get(id);

  Future<void> renameClassroom(String id, String newName) async {
    final c = _box.get(id);
    if (c == null) return;
    c.name = newName;
    await c.save();
    notifyListeners();
  }

  Future<void> deleteClassroom(String id) async {
    await _box.delete(id);
    notifyListeners();
  }

  Future<void> addStudent(String classId, String studentName) async {
    final c = _box.get(classId);
    if (c == null) return;
    final student = Student(id: _genId(), name: studentName);
    c.students.add(student);
    await c.save();
    notifyListeners();
  }

  Future<void> removeStudent(String classId, String studentId) async {
    final c = _box.get(classId);
    if (c == null) return;
    c.students.removeWhere((s) => s.id == studentId);
    await c.save();
    notifyListeners();
  }

  Future<void> updateStudentImage(
    String classId,
    String studentId,
    String? imagePath,
  ) async {
    final c = _box.get(classId);
    if (c == null) return;
    final studentIndex = c.students.indexWhere((s) => s.id == studentId);
    if (studentIndex == -1) return;
    c.students[studentIndex].imagePath = imagePath;
    await c.save();
    notifyListeners();
  }

  Future<void> saveAttendance(
    String classId,
    Map<String, bool> presentMap, {
    int? slotId,
  }) async {
    final c = _box.get(classId);
    if (c == null) return;

    final presentStudentIds = <String>[];
    for (final s in c.students) {
      final present = presentMap[s.id] ?? false;
      if (present) {
        s.presentCount += 1;
        presentStudentIds.add(s.id);
      } else {
        s.absentCount += 1;
      }
    }

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    c.attendanceDates.add(todayDate);

    // Find slot info
    String slotName = 'Unknown Slot';
    if (slotId != null) {
      final slot = TimeSlot.defaultSlots.firstWhere(
        (s) => s.id == slotId,
        orElse: () => TimeSlot(
          id: slotId,
          name: 'Slot $slotId',
          startTime: const TimeOfDay(hour: 0, minute: 0),
          endTime: const TimeOfDay(hour: 0, minute: 0),
        ),
      );
      slotName = slot.name;
    }

    // Create session record
    final session = AttendanceSession(
      id: _genId(),
      date: today,
      slotId: slotId ?? 0,
      slotName: slotName,
      presentStudentIds: presentStudentIds,
      totalStudents: c.students.length,
    );
    c.sessions.add(session);

    await c.save();
    notifyListeners();
  }

  List<Classroom> searchClassrooms(String query) {
    final q = query.toLowerCase();
    return _classrooms.where((c) => c.name.toLowerCase().contains(q)).toList();
  }

  List<(Classroom, Student)> searchStudents(String query) {
    final q = query.toLowerCase();
    final results = <(Classroom, Student)>[];
    for (final c in _classrooms) {
      for (final s in c.students) {
        if (s.name.toLowerCase().contains(q)) {
          results.add((c, s));
        }
      }
    }
    return results;
  }

  Future<void> resetAll() async {
    await _box.clear();
    _classrooms = [];
    notifyListeners();
  }
}
