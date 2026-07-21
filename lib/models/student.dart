import 'package:hive/hive.dart';

class Student extends HiveObject {
  final String id;
  String name;
  int presentCount;
  int absentCount;
  String? imagePath;

  Student({
    required this.id,
    required this.name,
    this.presentCount = 0,
    this.absentCount = 0,
    this.imagePath,
  });

  int get totalSessions => presentCount + absentCount;

  double get attendancePercentage {
    final total = totalSessions;
    if (total == 0) return 0;
    return (presentCount / total) * 100.0;
  }
}

class StudentAdapter extends TypeAdapter<Student> {
  @override
  final int typeId = 0;

  @override
  Student read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Student(
      id: fields[0] as String,
      name: fields[1] as String,
      presentCount: fields[2] as int,
      absentCount: fields[3] as int,
      imagePath: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Student obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.presentCount)
      ..writeByte(3)
      ..write(obj.absentCount)
      ..writeByte(4)
      ..write(obj.imagePath);
  }
}
