import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/models/app_user_model.dart';
import '../cubit/registrar_cubit.dart';
import '../models/registrar_models.dart';

class StudentRegistrarView extends StatelessWidget {
  const StudentRegistrarView({super.key});

  static const List<String> _quickQuestions = [
    'What are the requirements for TOR & OJT Clearance?',
    'How do I claim my Midterm Exam Permit?',
    'How long does Certificate of Enrollment take?',
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegistrarCubit, RegistrarState>(
      builder: (context, state) {
        final authState = context.watch<AuthCubit>().state;
        final currentUser = authState is Authenticated ? authState.user : null;
        final myRequests = state.requests
            .where((request) => request.studentUid == currentUser?.uid)
            .toList();

        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            // Student USN Identity & New Request Header
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.amaMaroonLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.account_balance,
                      color: AppColors.amaMaroon,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Registrar Self-Service',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'USN: ${currentUser?.usnOrEmployeeId ?? 'N/A'} • ${currentUser?.fullName ?? 'Student'}',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: currentUser == null
                        ? null
                        : () => _showNewRequestDialog(context, currentUser),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.amaMaroon,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Request'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Text(
                'My Document Requests',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
              ),
            ),

            ...myRequests.map(
              (req) => _StudentRequestCard(
                request: req,
                onOpenQr: () => _showQrClaimStubDialog(context, req),
              ),
            ),

            const SizedBox(height: 8),

            // Offline Registrar & Student Handbook AI Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color.fromRGBO(123, 31, 162, 0.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        size: 18,
                        color: Color(0xFF6A1B9A),
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Offline Registrar & Handbook AI',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                            color: Color(0xFF4A148C),
                          ),
                        ),
                      ),
                      Text(
                        'SQLite RAG',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.successGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap a common Registrar question below for instant offline answers:',
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _quickQuestions.map((q) {
                      return ActionChip(
                        label: Text(
                          q,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        backgroundColor: const Color(0xFFF3E5F5),
                        onPressed: () => context
                            .read<RegistrarCubit>()
                            .askOfflineHandbookAi(q),
                      );
                    }).toList(),
                  ),
                  if (state.isAiThinking) ...[
                    const SizedBox(height: 12),
                    const LinearProgressIndicator(color: Color(0xFF6A1B9A)),
                  ] else if (state.handbookAiAnswer != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        state.handbookAiAnswer!,
                        style: const TextStyle(fontSize: 12.5, height: 1.45),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Digital Trimester Clearance Checklist
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Trimester Clearance Status',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...state.clearanceItems.map(
                    (item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            item.isCleared
                                ? Icons.check_circle
                                : Icons.pending_actions,
                            size: 20,
                            color: item.isCleared
                                ? AppColors.successGreen
                                : Colors.orange[800],
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.officeName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  item.remarks,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  void _showNewRequestDialog(BuildContext context, AppUserModel user) {
    String selectedDoc = 'Certificate of Enrollment (COE)';
    final purposeCtrl = TextEditingController();

    final docOptions = [
      'Certificate of Enrollment (COE)',
      'Certified True Copy of Grades',
      'Transcript of Records (TOR)',
      'Good Moral Certificate',
      'School ID Replacement',
    ];

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('New Registrar Request'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedDoc,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Document Type'),
                  items: docOptions
                      .map(
                        (doc) => DropdownMenuItem(
                          value: doc,
                          child: Text(doc, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedDoc = val);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: purposeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Purpose',
                    hintText: 'e.g. OJT Requirement, Scholarship',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.amaMaroon,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                await context.read<RegistrarCubit>().submitDocumentRequest(
                  user: user,
                  documentType: selectedDoc,
                  purpose: purposeCtrl.text,
                );
                if (!context.mounted) return;
                Navigator.pop(dialogCtx);
              },
              child: const Text('Submit Request'),
            ),
          ],
        ),
      ),
    );
  }

  void _showQrClaimStubDialog(BuildContext context, DocumentRequestModel req) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.qr_code_2, color: AppColors.amaMaroon),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Registrar QR Claim Stub',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.amaMaroon, width: 2),
              ),
              child: CustomPaint(
                size: const Size(150, 150),
                painter: _DeterministicQrPainter(seed: req.referenceCode),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              req.referenceCode,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                letterSpacing: 1.2,
                color: AppColors.amaMaroon,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${req.studentName} • USN ${req.studentUsn}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              req.documentType,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey[700]),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Present this offline QR pass at Registrar Window 1 (Ara Vista Campus) with your School ID.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.successGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}

class _StudentRequestCard extends StatelessWidget {
  final DocumentRequestModel request;
  final VoidCallback onOpenQr;

  const _StudentRequestCard({required this.request, required this.onOpenQr});

  @override
  Widget build(BuildContext context) {
    final (String label, Color bg, Color fg) = switch (request.status) {
      RequestStatus.submitted => (
        'Submitted',
        const Color(0xFFEEEEEE),
        Colors.black87,
      ),
      RequestStatus.processing => (
        'Processing',
        const Color(0xFFFFF8E1),
        const Color(0xFFEF6C00),
      ),
      RequestStatus.readyForPickup => (
        'Ready for Pickup',
        const Color(0xFFE8F5E9),
        AppColors.successGreen,
      ),
      RequestStatus.claimed => (
        'Claimed',
        const Color(0xFFE3F2FD),
        AppColors.virtualBlue,
      ),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.referenceCode,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: AppColors.amaMaroon,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            request.documentType,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 2),
          Text(
            'Purpose: ${request.purpose} • ${request.dateRequested}',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          if (request.status == RequestStatus.readyForPickup) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onOpenQr,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.successGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                ),
                icon: const Icon(Icons.qr_code, size: 18),
                label: const Text('Show QR Claim Stub'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DeterministicQrPainter extends CustomPainter {
  final String seed;
  const _DeterministicQrPainter({required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black87;
    const gridSize = 15;
    final cellSize = size.width / gridSize;
    final hash = seed.codeUnits.fold(0, (a, b) => a * 31 + b);

    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        final inTopLeft = r < 4 && c < 4;
        final inTopRight = r < 4 && c >= gridSize - 4;
        final inBottomLeft = r >= gridSize - 4 && c < 4;

        bool fill = false;
        if (inTopLeft || inTopRight || inBottomLeft) {
          final lr = r % (gridSize - 4);
          final lc = c % (gridSize - 4);
          fill =
              lr == 0 || lr == 3 || lc == 0 || lc == 3 || (lr == 1 && lc == 1);
        } else {
          fill = ((hash + r * 17 + c * 23) % 3) == 0;
        }

        if (fill) {
          canvas.drawRect(
            Rect.fromLTWH(
              c * cellSize,
              r * cellSize,
              cellSize - 1,
              cellSize - 1,
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DeterministicQrPainter oldDelegate) =>
      oldDelegate.seed != seed;
}
