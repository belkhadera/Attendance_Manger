import 'package:hive_flutter/hive_flutter.dart';
import '../models/student.dart';
import '../models/classroom.dart';
import '../models/attendance_session.dart';

class HiveService {
  static const String classroomsBoxName = 'classrooms';
  static const String settingsBoxName = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(StudentAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ClassroomAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(AttendanceSessionAdapter());
    }
    await Hive.openBox<Classroom>(classroomsBoxName);
    await Hive.openBox(settingsBoxName);
  }

  static Box<Classroom> get classroomsBox => Hive.box<Classroom>(classroomsBoxName);
  static Box get settingsBox => Hive.box(settingsBoxName);
}

