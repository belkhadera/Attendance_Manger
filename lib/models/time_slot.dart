import 'package:flutter/material.dart';

class TimeSlot {
  final int id;
  final String name;
  final TimeOfDay startTime;
  final TimeOfDay endTime;

  TimeSlot({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
  });

  bool isFinished() {
    final now = DateTime.now();
    final nowTime = TimeOfDay.fromDateTime(now);
    
    // Convert both to minutes for easy comparison
    final nowMinutes = nowTime.hour * 60 + nowTime.minute;
    final endMinutes = endTime.hour * 60 + endTime.minute;
    
    return nowMinutes > endMinutes;
  }

  bool isActive() {
    final now = DateTime.now();
    final nowTime = TimeOfDay.fromDateTime(now);
    
    final nowMinutes = nowTime.hour * 60 + nowTime.minute;
    final startMinutes = startTime.hour * 60 + startTime.minute;
    final endMinutes = endTime.hour * 60 + endTime.minute;
    
    return nowMinutes >= startMinutes && nowMinutes <= endMinutes;
  }

  bool isUpcoming() {
    final now = DateTime.now();
    final nowTime = TimeOfDay.fromDateTime(now);
    
    final nowMinutes = nowTime.hour * 60 + nowTime.minute;
    final startMinutes = startTime.hour * 60 + startTime.minute;
    
    return nowMinutes < startMinutes;
  }

  static List<TimeSlot> get defaultSlots => [
    TimeSlot(
      id: 1,
      name: 'Slot 1',
      startTime: const TimeOfDay(hour: 8, minute: 30),
      endTime: const TimeOfDay(hour: 10, minute: 30),
    ),
    TimeSlot(
      id: 2,
      name: 'Slot 2',
      startTime: const TimeOfDay(hour: 10, minute: 30),
      endTime: const TimeOfDay(hour: 12, minute: 30),
    ),
    TimeSlot(
      id: 3,
      name: 'Slot 3',
      startTime: const TimeOfDay(hour: 14, minute: 0),
      endTime: const TimeOfDay(hour: 16, minute: 0),
    ),
    TimeSlot(
      id: 4,
      name: 'Slot 4',
      startTime: const TimeOfDay(hour: 16, minute: 0),
      endTime: const TimeOfDay(hour: 18, minute: 0),
    ),
  ];
}
