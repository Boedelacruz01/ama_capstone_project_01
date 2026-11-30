import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/models/app_user_model.dart';
import '../data/registrar_repository.dart';
import '../models/registrar_models.dart';

class RegistrarState extends Equatable {
  const RegistrarState({
    this.adminSubTab = 0,
    this.requests = const [],
    this.populations = const [],
    this.clearanceItems = const [],
    this.isLoading = false,
    this.isAiThinking = false,
    this.selectedQuestion,
    this.handbookAiAnswer,
    this.errorMessage,
  });

  final int adminSubTab;
  final List<DocumentRequestModel> requests;
  final List<CoursePopulationModel> populations;
  final List<ClearanceItemModel> clearanceItems;
  final bool isLoading;
  final bool isAiThinking;
  final String? selectedQuestion;
  final String? handbookAiAnswer;
  final String? errorMessage;

  int get totalCampusStudents =>
      populations.fold(0, (total, item) => total + item.totalEnrolled);

  RegistrarState copyWith({
    int? adminSubTab,
    List<DocumentRequestModel>? requests,
    List<CoursePopulationModel>? populations,
    List<ClearanceItemModel>? clearanceItems,
    bool? isLoading,
    bool? isAiThinking,
    String? selectedQuestion,
    String? handbookAiAnswer,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RegistrarState(
      adminSubTab: adminSubTab ?? this.adminSubTab,
      requests: requests ?? this.requests,
      populations: populations ?? this.populations,
      clearanceItems: clearanceItems ?? this.clearanceItems,
      isLoading: isLoading ?? this.isLoading,
      isAiThinking: isAiThinking ?? this.isAiThinking,
      selectedQuestion: selectedQuestion ?? this.selectedQuestion,
      handbookAiAnswer: handbookAiAnswer ?? this.handbookAiAnswer,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    adminSubTab,
    requests,
    populations,
    clearanceItems,
    isLoading,
    isAiThinking,
    selectedQuestion,
    handbookAiAnswer,
    errorMessage,
  ];
}

class RegistrarCubit extends Cubit<RegistrarState> {
  RegistrarCubit({RegistrarRepository? repository})
    : _repository = repository ?? RegistrarRepository(),
      super(const RegistrarState());

  final RegistrarRepository _repository;
  StreamSubscription<List<DocumentRequestModel>>? _requestsSubscription;
  StreamSubscription<List<CoursePopulationModel>>? _populationsSubscription;
  StreamSubscription<List<ClearanceItemModel>>? _clearanceSubscription;

  void connectToFirestore(AppUserModel user) {
    disconnectFromFirestore();
    emit(state.copyWith(isLoading: true, clearError: true));
    _requestsSubscription = _repository
        .watchRequests(user)
        .listen(
          (requests) =>
              emit(state.copyWith(requests: requests, isLoading: false)),
          onError: _handleStreamError,
        );
    _populationsSubscription = _repository.watchPopulations().listen(
      (populations) => emit(state.copyWith(populations: populations)),
      onError: _handleStreamError,
    );
    _clearanceSubscription = _repository
        .watchClearance(user)
        .listen(
          (items) => emit(state.copyWith(clearanceItems: items)),
          onError: _handleStreamError,
        );
  }

  void disconnectFromFirestore() {
    _requestsSubscription?.cancel();
    _populationsSubscription?.cancel();
    _clearanceSubscription?.cancel();
    _requestsSubscription = null;
    _populationsSubscription = null;
    _clearanceSubscription = null;
    if (!isClosed) {
      emit(
        state.copyWith(
          requests: const [],
          populations: const [],
          clearanceItems: const [],
          isLoading: false,
          clearError: true,
        ),
      );
    }
  }

  void _handleStreamError(Object error) {
    emit(state.copyWith(isLoading: false, errorMessage: error.toString()));
  }

  void setAdminSubTab(int index) {
    emit(state.copyWith(adminSubTab: index));
  }

  Future<bool> savePopulation(CoursePopulationModel population) async {
    try {
      await _repository.savePopulation(population);
      emit(state.copyWith(clearError: true));
      return true;
    } on FirebaseException catch (error) {
      emit(
        state.copyWith(
          errorMessage: error.message ?? 'Could not save population data.',
        ),
      );
      return false;
    } on StateError catch (error) {
      emit(state.copyWith(errorMessage: error.message));
      return false;
    }
  }

  Future<bool> deletePopulation(String programCode) async {
    try {
      await _repository.deletePopulation(programCode);
      emit(state.copyWith(clearError: true));
      return true;
    } on FirebaseException catch (error) {
      emit(
        state.copyWith(
          errorMessage: error.message ?? 'Could not delete the population.',
        ),
      );
      return false;
    }
  }

  Future<bool> saveClearance(ClearanceItemModel item) async {
    try {
      await _repository.saveClearance(item);
      emit(state.copyWith(clearError: true));
      return true;
    } on FirebaseException catch (error) {
      emit(
        state.copyWith(
          errorMessage: error.message ?? 'Could not save the clearance item.',
        ),
      );
      return false;
    } on StateError catch (error) {
      emit(state.copyWith(errorMessage: error.message));
      return false;
    }
  }

  Future<bool> deleteClearance(String id) async {
    try {
      await _repository.deleteClearance(id);
      emit(state.copyWith(clearError: true));
      return true;
    } on FirebaseException catch (error) {
      emit(
        state.copyWith(
          errorMessage: error.message ?? 'Could not delete the clearance item.',
        ),
      );
      return false;
    }
  }

  Future<void> submitDocumentRequest({
    required AppUserModel user,
    required String documentType,
    required String purpose,
  }) async {
    try {
      await _repository.submitRequest(
        user: user,
        documentType: documentType,
        purpose: purpose,
      );
      emit(state.copyWith(clearError: true));
    } on FirebaseException catch (error) {
      emit(
        state.copyWith(
          errorMessage: error.message ?? 'Could not submit the request.',
        ),
      );
    } on StateError catch (error) {
      emit(state.copyWith(errorMessage: error.message));
    }
  }

  Future<void> advanceRequestStatus(String requestId) async {
    try {
      await _repository.advanceRequestStatus(requestId);
      emit(state.copyWith(clearError: true));
    } on FirebaseException catch (error) {
      emit(
        state.copyWith(
          errorMessage: error.message ?? 'Could not update the request.',
        ),
      );
    } on StateError catch (error) {
      emit(state.copyWith(errorMessage: error.message));
    }
  }

  Future<void> askOfflineHandbookAi(String question) async {
    emit(state.copyWith(isAiThinking: true, selectedQuestion: question));
    await Future.delayed(const Duration(milliseconds: 550));
    final answer = switch (question) {
      'What are the requirements for TOR & OJT Clearance?' =>
        '1. Cleared status across Library, Lab, Accounting, and Dean’s Office.\n'
            '2. Validated AMA Student ID (11-digit USN) & 2x2 ID photo.\n'
            '3. Processing takes 3–5 working days; claim at Window 1 using your app QR stub.',
      'How do I claim my Midterm Exam Permit?' =>
        '1. Ensure current trimester installment is posted.\n'
            '2. Present your digital clearance pass or validated ID at Registrar Window 2 (8:00 AM – 5:00 PM).',
      _ =>
        '1. Submit a Certificate of Enrollment (COE) or Grades request in this tab.\n'
            '2. Wait for the registrar to update your request status, then show your QR Claim Stub at Window 1.',
    };
    emit(state.copyWith(isAiThinking: false, handbookAiAnswer: answer));
  }

  @override
  Future<void> close() {
    disconnectFromFirestore();
    return super.close();
  }
}
