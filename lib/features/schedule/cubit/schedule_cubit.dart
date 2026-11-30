import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../features/auth/models/app_user_model.dart';
import '../data/schedule_repository.dart';
import '../models/class_course_model.dart';
import 'schedule_state.dart';

class ScheduleCubit extends Cubit<ScheduleState> {
  ScheduleCubit({ScheduleRepository? repository})
    : _repository = repository ?? ScheduleRepository(),
      super(const ScheduleState());

  final ScheduleRepository _repository;
  StreamSubscription<List<ClassCourseModel>>? _subscription;

  void connectToFirestore(AppUserModel user) {
    disconnectFromFirestore();
    emit(state.copyWith(isLoading: true, clearError: true));
    final section = user.sectionOrTitle.split(' • ').first.trim();
    _subscription = _repository
        .watchCourses(
          role: user.role,
          uid: user.uid,
          usn: user.usnOrEmployeeId,
          section: section,
        )
        .listen(
          (courses) => emit(state.copyWith(courses: courses, isLoading: false)),
          onError: (Object error) => emit(
            state.copyWith(isLoading: false, errorMessage: error.toString()),
          ),
        );
  }

  void disconnectFromFirestore() {
    _subscription?.cancel();
    _subscription = null;
    if (!isClosed) {
      emit(
        state.copyWith(courses: const [], isLoading: false, clearError: true),
      );
    }
  }

  void selectDay(String day) {
    emit(state.copyWith(selectedDay: day));
  }

  Future<void> addClass(ClassCourseModel newCourse) async {
    try {
      await _repository.addCourse(newCourse);
      emit(state.copyWith(clearError: true));
    } on FirebaseException catch (error) {
      emit(
        state.copyWith(
          errorMessage: error.message ?? 'Could not save this class.',
        ),
      );
    } on StateError catch (error) {
      emit(state.copyWith(errorMessage: error.message));
    }
  }

  Future<void> enrollStudentByUsn(String courseId, String rawUsn) async {
    try {
      await _repository.enrollStudentByUsn(courseId, rawUsn);
      emit(state.copyWith(clearError: true));
    } on FirebaseException catch (error) {
      emit(
        state.copyWith(
          errorMessage: error.message ?? 'Could not enroll this student.',
        ),
      );
    } on StateError catch (error) {
      emit(state.copyWith(errorMessage: error.message));
    }
  }

  Future<void> removeStudentFromClass(String courseId, String usn) async {
    try {
      await _repository.removeStudentFromClass(courseId, usn);
      emit(state.copyWith(clearError: true));
    } on FirebaseException catch (error) {
      emit(
        state.copyWith(
          errorMessage: error.message ?? 'Could not remove this student.',
        ),
      );
    }
  }

  @override
  Future<void> close() {
    disconnectFromFirestore();
    return super.close();
  }
}
