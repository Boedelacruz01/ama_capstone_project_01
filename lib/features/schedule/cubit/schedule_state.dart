import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/class_course_model.dart';

class ScheduleState extends Equatable {
  final String selectedDay;
  final List<ClassCourseModel> courses;

  const ScheduleState({
    required this.selectedDay,
    required this.courses,
  });

  ScheduleState copyWith({
    String? selectedDay,
    List<ClassCourseModel>? courses,
  }) {
    return ScheduleState(
      selectedDay: selectedDay ?? this.selectedDay,
      courses: courses ?? this.courses,
    );
  }

  @override
  List<Object?> get props => [selectedDay, courses];
}

class ScheduleCubit extends Cubit<ScheduleState> {
  ScheduleCubit()
      : super(
          const ScheduleState(
            selectedDay: 'Thu',
            courses: [
              ClassCourseModel(
                id: 'c1',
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
                enrolledUsns: ['23001122334', '23009988776', '23004455667'],
              ),
              ClassCourseModel(
                id: 'c2',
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
                enrolledUsns: ['23001122334', '23005566778'],
              ),
              ClassCourseModel(
                id: 'c3',
                subjectCode: 'CS3202',
                subjectTitle: 'Automata & Formal Languages',
                section: 'BSIT 3A',
                dayOfWeek: 'Fri',
                timeSlot: '09:00 AM - 12:00 PM',
                isOnCampus: false,
                roomOrLink: 'Virtual Room • Class Channel',
                professorName: 'Prof. Carlo Mendoza',
                professorDept: 'College of Computer Studies',
                consultationHours: 'Wed 02:00 PM - 04:00 PM',
                joinCode: 'AMA-903',
                enrolledUsns: ['23001122334'],
              ),
            ],
          ),
        );

  void selectDay(String day) {
    emit(state.copyWith(selectedDay: day));
  }

  // Faculty Action: Add a new class
  void addClass(ClassCourseModel newCourse) {
    emit(state.copyWith(courses: [newCourse, ...state.courses]));
  }

  // Faculty Action: Enroll a student by 11-digit USN
  void enrollStudentByUsn(String courseId, String usn) {
    final cleanedUsn = usn.trim();
    if (cleanedUsn.isEmpty) return;

    final updatedList = state.courses.map((course) {
      if (course.id == courseId && !course.enrolledUsns.contains(cleanedUsn)) {
        return course.copyWith(
          enrolledUsns: [...course.enrolledUsns, cleanedUsn],
        );
      }
      return course;
    }).toList();

    emit(state.copyWith(courses: updatedList));
  }

  // Faculty Action: Remove an enrolled student by USN
  void removeStudentFromClass(String courseId, String usn) {
    final updatedList = state.courses.map((course) {
      if (course.id == courseId) {
        return course.copyWith(
          enrolledUsns:
              course.enrolledUsns.where((item) => item != usn).toList(),
        );
      }
      return course;
    }).toList();

    emit(state.copyWith(courses: updatedList));
  }
}