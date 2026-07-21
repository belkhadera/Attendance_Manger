import 'package:hive/hive.dart';
import 'student.dart';
import 'attendance_session.dart';

class Classroom extends HiveObject {
  final String id;
  String name;
  List<Student> students;
  List<DateTime> attendanceDates;
  List<AttendanceSession> sessions;

  Classroom({
    required this.id,
    required this.name,
    List<Student>? students,
    List<DateTime>? attendanceDates,
    List<AttendanceSession>? sessions,
  }) : students = students ?? <Student>[],
       attendanceDates = attendanceDates ?? <DateTime>[],
       sessions = sessions ?? <AttendanceSession>[];

  int get totalSessions => attendanceDates.length;

  double get averageAttendanceRate {
    if (students.isEmpty) return 0;
    final rates = students.map((s) => s.attendancePercentage).toList();
    if (rates.isEmpty) return 0;
    return rates.reduce((a, b) => a + b) / rates.length;
  }

  Student? get bestAttendanceStudent {
    if (students.isEmpty) return null;
    students.sort(
      (a, b) => b.attendancePercentage.compareTo(a.attendancePercentage),
    );
    return students.first;
  }

  Student? get lowestAttendanceStudent {
    if (students.isEmpty) return null;
    students.sort(
      (a, b) => a.attendancePercentage.compareTo(b.attendancePercentage),
    );
    return students.first;
  }
}

class ClassroomAdapter extends TypeAdapter<Classroom> {
  @override
  final int typeId = 1;

  @override
  Classroom read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Classroom(
      id: fields[0] as String,
      name: fields[1] as String,
      students: (fields[2] as List).cast<Student>(),
      attendanceDates: (fields[3] as List).cast<DateTime>(),
      sessions: fields[4] != null
          ? (fields[4] as List).cast<AttendanceSession>()
          : <AttendanceSession>[],
    );
  }

  @override
  void write(BinaryWriter writer, Classroom obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.students)
      ..writeByte(3)
      ..write(obj.attendanceDates)
      ..writeByte(4)
      ..write(obj.sessions);
  }
}
