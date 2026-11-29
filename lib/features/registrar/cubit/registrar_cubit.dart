import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/registrar_models.dart';

class RegistrarState extends Equatable {
  final int adminSubTab; // 0 = USN Population Analytics, 1 = Request Queue
  final List<DocumentRequestModel> requests;
  final List<CoursePopulationModel> populations;
  final List<ClearanceItemModel> clearanceItems;
  final bool isAiThinking;
  final String? selectedQuestion;
  final String? handbookAiAnswer;

  const RegistrarState({
    this.adminSubTab = 0,
    required this.requests,
    required this.populations,
    required this.clearanceItems,
    this.isAiThinking = false,
    this.selectedQuestion,
    this.handbookAiAnswer,
  });

  int get totalCampusStudents =>
      populations.fold(0, (sum, item) => sum + item.totalEnrolled);

  RegistrarState copyWith({
    int? adminSubTab,
    List<DocumentRequestModel>? requests,
    List<CoursePopulationModel>? populations,
    List<ClearanceItemModel>? clearanceItems,
    bool? isAiThinking,
    String? selectedQuestion,
    String? handbookAiAnswer,
  }) {
    return RegistrarState(
      adminSubTab: adminSubTab ?? this.adminSubTab,
      requests: requests ?? this.requests,
      populations: populations ?? this.populations,
      clearanceItems: clearanceItems ?? this.clearanceItems,
      isAiThinking: isAiThinking ?? this.isAiThinking,
      selectedQuestion: selectedQuestion ?? this.selectedQuestion,
      handbookAiAnswer: handbookAiAnswer ?? this.handbookAiAnswer,
    );
  }

  @override
  List<Object?> get props => [
        adminSubTab,
        requests,
        populations,
        clearanceItems,
        isAiThinking,
        selectedQuestion,
        handbookAiAnswer,
      ];
}

class RegistrarCubit extends Cubit<RegistrarState> {
  RegistrarCubit()
      : super(
          const RegistrarState(
            requests: [
              DocumentRequestModel(
                id: 'req_1',
                referenceCode: 'AMA-REG-0412',
                studentName: 'Juan Dela Cruz',
                studentUsn: '23001122334',
                program: 'BSIT 3A',
                documentType: 'Certificate of Enrollment (COE)',
                purpose: 'OJT / Internship Application',
                dateRequested: 'Nov 20, 2026',
                status: RequestStatus.readyForPickup,
              ),
              DocumentRequestModel(
                id: 'req_2',
                referenceCode: 'AMA-REG-0419',
                studentName: 'Juan Dela Cruz',
                studentUsn: '23001122334',
                program: 'BSIT 3A',
                documentType: 'Certified True Copy of Grades',
                purpose: 'Scholarship Renewal',
                dateRequested: 'Nov 22, 2026',
                status: RequestStatus.processing,
              ),
              DocumentRequestModel(
                id: 'req_3',
                referenceCode: 'AMA-REG-0423',
                studentName: 'Sarah Delos Reyes',
                studentUsn: '23009988776',
                program: 'BSIT 3A',
                documentType: 'Transcript of Records (TOR - Evaluation)',
                purpose: 'Academic Evaluation',
                dateRequested: 'Nov 23, 2026',
                status: RequestStatus.submitted,
              ),
            ],
            populations: [
              CoursePopulationModel(
                programCode: 'BSIT',
                programName: 'BS Information Technology',
                firstYear: 142,
                secondYear: 128,
                thirdYear: 115,
                fourthYear: 96,
              ),
              CoursePopulationModel(
                programCode: 'BSCS',
                programName: 'BS Computer Science',
                firstYear: 68,
                secondYear: 54,
                thirdYear: 49,
                fourthYear: 41,
              ),
              CoursePopulationModel(
                programCode: 'BSCpE',
                programName: 'BS Computer Engineering',
                firstYear: 52,
                secondYear: 44,
                thirdYear: 38,
                fourthYear: 33,
              ),
              CoursePopulationModel(
                programCode: 'BSA / BSBA',
                programName: 'Accountancy & Business Admin',
                firstYear: 89,
                secondYear: 76,
                thirdYear: 64,
                fourthYear: 58,
              ),
              CoursePopulationModel(
                programCode: 'SHS',
                programName: 'Senior High School (ICT / STEM / ABM)',
                firstYear: 165,
                secondYear: 148,
                thirdYear: 0,
                fourthYear: 0,
              ),
            ],
            clearanceItems: [
              ClearanceItemModel(
                officeName: 'Library & Learning Commons',
                remarks: 'No unreturned books or overdue fines',
                isCleared: true,
              ),
              ClearanceItemModel(
                officeName: 'CCS Computer Laboratory',
                remarks: 'Equipment accountability cleared',
                isCleared: true,
              ),
              ClearanceItemModel(
                officeName: 'Accounting / Cashier Window',
                remarks: 'Midterm installment verified',
                isCleared: true,
              ),
              ClearanceItemModel(
                officeName: 'Office of the Registrar',
                remarks: 'Pending Form 137 / PSA Birth Certificate copy',
                isCleared: false,
              ),
            ],
          ),
        );

  void setAdminSubTab(int index) {
    emit(state.copyWith(adminSubTab: index));
  }

  // Student Action: Submit a new document request
  void submitDocumentRequest({
    required String documentType,
    required String purpose,
  }) {
    final codeNum = 424 + state.requests.length;
    final newReq = DocumentRequestModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      referenceCode: 'AMA-REG-0$codeNum',
      studentName: 'Juan Dela Cruz',
      studentUsn: '23001122334',
      program: 'BSIT 3A',
      documentType: documentType,
      purpose: purpose.trim().isEmpty ? 'General Academic Purpose' : purpose.trim(),
      dateRequested: 'Today',
      status: RequestStatus.submitted,
    );

    emit(state.copyWith(requests: [newReq, ...state.requests]));
  }

  // Registrar Admin Action: Advance request status in real time
  void advanceRequestStatus(String requestId) {
    final updated = state.requests.map((req) {
      if (req.id != requestId) return req;
      final nextStatus = switch (req.status) {
        RequestStatus.submitted => RequestStatus.processing,
        RequestStatus.processing => RequestStatus.readyForPickup,
        RequestStatus.readyForPickup => RequestStatus.claimed,
        RequestStatus.claimed => RequestStatus.claimed,
      };
      return req.copyWith(status: nextStatus);
    }).toList();

    emit(state.copyWith(requests: updated));
  }

  // Offline Local RAG Assistant for AMA Cavite Registrar Rules
  Future<void> askOfflineHandbookAi(String question) async {
    emit(
      state.copyWith(
        isAiThinking: true,
        selectedQuestion: question,
      ),
    );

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
            '2. Wait for the push alert marking your status as "Ready for Pickup", then show your QR Claim Stub at Window 1.',
    };

    emit(
      state.copyWith(
        isAiThinking: false,
        handbookAiAnswer: answer,
      ),
    );
  }
}