import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/class_course_model.dart';
import 'schedule_state.dart';

class ScheduleCubit extends Cubit<ScheduleState> {
  ScheduleCubit()
      : super(
          const ScheduleState(
            selectedDay: 'Thu',
            courses: [
              ClassCourseModel(
                id: 'c_it3201',
                subjectCode: 'IT3201',
                subjectTitle: 'Mobile Application Development',
                section: 'BSIT 3A',
                dayOfWeek: 'Thu',
                timeSlot: '08:00 AM - 11:00 AM',
                isOnCampus: true,
                roomOrLink: 'Computer Lab 2 • Ara Vista',
                professorName: 'Engr. Mark Santos',
                professorDept: 'College of Computer Studies',
                consultationHours: 'Thu 01:00 PM - 03:00 PM',
                joinCode: 'AMA-842',
                enrolledUsns: [
                  '23001122334',
                  '23001122335',
                  '23001122336',
                ],
              ),
              ClassCourseModel(
                id: 'c_it3204',
                subjectCode: 'IT3204',
                subjectTitle: 'Information Assurance & Security',
                section: 'BSIT 3A',
                dayOfWeek: 'Thu',
                timeSlot: '01:00 PM - 04:00 PM',
                isOnCampus: true,
                roomOrLink: 'Cisco Networking Lab',
                professorName: 'Prof. Elena Reyes',
                professorDept: 'College of Computer Studies',
                consultationHours: 'Fri 10:00 AM - 12:00 PM',
                joinCode: 'AMA-519',
                enrolledUsns: [
                  '23001122334',
                  '23001122337',
                ],
              ),
              ClassCourseModel(
                id: 'c_cs3202',
                subjectCode: 'CS3202',
                subjectTitle: 'Automata & Formal Languages',
                section: 'BSIT 3A',
                dayOfWeek: 'Fri',
                timeSlot: '09:00 AM - 12:00 PM',
                isOnCampus: false,
                roomOrLink: 'Virtual Room • Class Channel',
                professorName: 'Dr. Ramon Mendoza',
                professorDept: 'College of Computer Studies',
                consultationHours: 'Fri 02:00 PM - 04:00 PM',
                joinCode: 'AMA-903',
                enrolledUsns: [
                  '23001122334',
                  '23001122335',
                  '23001122338',
                ],
              ),
            ],
          ),
        );

  void selectDay(String day) {
    emit(state.copyWith(selectedDay: day));
  }

  void addClass(ClassCourseModel newCourse) {
    emit(state.copyWith(courses: [newCourse, ...state.courses]));
  }

  void enrollStudentByUsn(String courseId, String rawUsn) {
    final cleanedUsn = rawUsn.trim();
    if (!RegExp(r'^\d{11}$').hasMatch(cleanedUsn)) return;

    final updated = state.courses.map((course) {
      if (course.id != courseId) return course;
      if (course.enrolledUsns.contains(cleanedUsn)) return course;

      return course.copyWith(
        enrolledUsns: [...course.enrolledUsns, cleanedUsn],
      );
    }).toList();

    emit(state.copyWith(courses: updated));
  }

  void removeStudentFromClass(String courseId, String usn) {
    final updated = state.courses.map((course) {
      if (course.id != courseId) return course;
      return course.copyWith(
        enrolledUsns: course.enrolledUsns.where((item) => item != usn).toList(),
      );
    }).toList();

    emit(state.copyWith(courses: updated));
  }
}