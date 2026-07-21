import 'package:hive/hive.dart';

class AttendanceSession extends HiveObject {
  final String id;
  final DateTime date;
  final int slotId;
  final String slotName;
  final List<String> presentStudentIds;
  final int totalStudents;

  AttendanceSession({
    required this.id,
    required this.date,
    required this.slotId,
    required this.slotName,
    required this.presentStudentIds,
    required this.totalStudents,
  });

  int get presentCount => presentStudentIds.length;
  int get absentCount => totalStudents - presentCount;
  double get attendancePercentage =>
      totalStudents == 0 ? 0 : (presentCount / totalStudents) * 100;
}

class AttendanceSessionAdapter extends TypeAdapter<AttendanceSession> {
  @override
  final int typeId = 2;

  @override
  AttendanceSession read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AttendanceSession(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      slotId: fields[2] as int,
      slotName: fields[3] as String,
      presentStudentIds: (fields[4] as List).cast<String>(),
      totalStudents: fields[5] as int,
    );
  }

  @override
  void write(BinaryWriter writer, AttendanceSession obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.slotId)
      ..writeByte(3)
      ..write(obj.slotName)
      ..writeByte(4)
      ..write(obj.presentStudentIds)
      ..writeByte(5)
      ..write(obj.totalStudents);
  }
}
