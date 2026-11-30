import 'package:equatable/equatable.dart';

enum RequestStatus { submitted, processing, readyForPickup, claimed }

class DocumentRequestModel extends Equatable {
  final String id;
  final String studentUid;
  final String referenceCode;
  final String studentName;
  final String studentUsn;
  final String program;
  final String documentType;
  final String purpose;
  final String dateRequested;
  final RequestStatus status;

  const DocumentRequestModel({
    required this.id,
    required this.studentUid,
    required this.referenceCode,
    required this.studentName,
    required this.studentUsn,
    required this.program,
    required this.documentType,
    required this.purpose,
    required this.dateRequested,
    required this.status,
  });

  DocumentRequestModel copyWith({RequestStatus? status}) {
    return DocumentRequestModel(
      id: id,
      studentUid: studentUid,
      referenceCode: referenceCode,
      studentName: studentName,
      studentUsn: studentUsn,
      program: program,
      documentType: documentType,
      purpose: purpose,
      dateRequested: dateRequested,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
    id,
    studentUid,
    referenceCode,
    studentUsn,
    documentType,
    status,
  ];
}

class CoursePopulationModel extends Equatable {
  final String programCode;
  final String programName;
  final int firstYear;
  final int secondYear;
  final int thirdYear;
  final int fourthYear;

  const CoursePopulationModel({
    required this.programCode,
    required this.programName,
    required this.firstYear,
    required this.secondYear,
    required this.thirdYear,
    required this.fourthYear,
  });

  int get totalEnrolled => firstYear + secondYear + thirdYear + fourthYear;

  @override
  List<Object?> get props => [
    programCode,
    firstYear,
    secondYear,
    thirdYear,
    fourthYear,
  ];
}

class ClearanceItemModel extends Equatable {
  final String id;
  final String studentUid;
  final String studentUsn;
  final String officeName;
  final String remarks;
  final bool isCleared;

  const ClearanceItemModel({
    required this.id,
    required this.studentUid,
    required this.studentUsn,
    required this.officeName,
    required this.remarks,
    required this.isCleared,
  });

  @override
  List<Object?> get props => [
    id,
    studentUid,
    studentUsn,
    officeName,
    remarks,
    isCleared,
  ];
}
