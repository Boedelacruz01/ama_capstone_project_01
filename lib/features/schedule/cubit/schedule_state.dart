import 'package:equatable/equatable.dart';
import '../models/class_course_model.dart';

class ScheduleState extends Equatable {
  const ScheduleState({
    this.selectedDay = 'Thu',
    this.courses = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final String selectedDay;
  final List<ClassCourseModel> courses;
  final bool isLoading;
  final String? errorMessage;

  ScheduleState copyWith({
    String? selectedDay,
    List<ClassCourseModel>? courses,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ScheduleState(
      selectedDay: selectedDay ?? this.selectedDay,
      courses: courses ?? this.courses,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [selectedDay, courses, isLoading, errorMessage];
}
