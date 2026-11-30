import 'package:equatable/equatable.dart';

class ClassCourseModel extends Equatable {
  final String id;
  final String subjectCode;
  final String subjectTitle;
  final String section;
  final String dayOfWeek; // e.g., 'Thu'
  final String timeSlot; // e.g., '08:00 AM - 11:00 AM'
  final bool isOnCampus; // true = On-Campus Lab/Room, false = Virtual Mode
  final String roomOrLink;
  final String professorName;
  final String professorDept;
  final String consultationHours;
  final String joinCode;
  final List<String> enrolledUsns;

  const ClassCourseModel({
    required this.id,
    required this.subjectCode,
    required this.subjectTitle,
    required this.section,
    required this.dayOfWeek,
    required this.timeSlot,
    required this.isOnCampus,
    required this.roomOrLink,
    required this.professorName,
    required this.professorDept,
    required this.consultationHours,
    required this.joinCode,
    required this.enrolledUsns,
  });

  ClassCourseModel copyWith({
    String? id,
    String? subjectCode,
    String? subjectTitle,
    String? section,
    String? dayOfWeek,
    String? timeSlot,
    bool? isOnCampus,
    String? roomOrLink,
    String? professorName,
    String? professorDept,
    String? consultationHours,
    String? joinCode,
    List<String>? enrolledUsns,
  }) {
    return ClassCourseModel(
      id: id ?? this.id,
      subjectCode: subjectCode ?? this.subjectCode,
      subjectTitle: subjectTitle ?? this.subjectTitle,
      section: section ?? this.section,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      timeSlot: timeSlot ?? this.timeSlot,
      isOnCampus: isOnCampus ?? this.isOnCampus,
      roomOrLink: roomOrLink ?? this.roomOrLink,
      professorName: professorName ?? this.professorName,
      professorDept: professorDept ?? this.professorDept,
      consultationHours: consultationHours ?? this.consultationHours,
      joinCode: joinCode ?? this.joinCode,
      enrolledUsns: enrolledUsns ?? this.enrolledUsns,
    );
  }

  @override
  List<Object?> get props => [
        id,
        subjectCode,
        section,
        dayOfWeek,
        timeSlot,
        isOnCampus,
        enrolledUsns,
      ];
}
