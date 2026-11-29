import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../cubit/registrar_cubit.dart';
import '../models/registrar_models.dart';

class AdminPopulationView extends StatelessWidget {
  final bool isFacultyReadOnly;

  const AdminPopulationView({
    super.key,
    this.isFacultyReadOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegistrarCubit, RegistrarState>(
      builder: (context, state) {
        final displayedPopulations = isFacultyReadOnly
            ? state.populations
                .where((p) => ['BSIT', 'BSCS', 'BSCpE'].contains(p.programCode))
                .toList()
            : state.populations;

        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            // Campus Population Summary Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.amaMaroon, Color(0xFFA51D3D)],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            isFacultyReadOnly
                                ? 'CCS Department USN Headcount'
                                : 'AMA Cavite Verified Population',
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${state.totalCampusStudents} Active USNs',
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        const FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Trimester 2 • Ara Vista Campus, Gen. Trias',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.groups, color: Colors.white, size: 28),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Toggle Between USN Population & Document Request Queue (Registrar Admin only)
            if (!isFacultyReadOnly) ...[
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'USN Population',
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                      ),
                      selected: state.adminSubTab == 0,
                      showCheckmark: false,
                      selectedColor: AppColors.amaMaroon,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: state.adminSubTab == 0
                            ? Colors.white
                            : Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) =>
                          context.read<RegistrarCubit>().setAdminSubTab(0),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Requests (${state.requests.length})',
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                      ),
                      selected: state.adminSubTab == 1,
                      showCheckmark: false,
                      selectedColor: AppColors.amaMaroon,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: state.adminSubTab == 1
                            ? Colors.white
                            : Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) =>
                          context.read<RegistrarCubit>().setAdminSubTab(1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],

            if (isFacultyReadOnly || state.adminSubTab == 0)
              ...displayedPopulations.map(
                (pop) => _PopulationBreakdownCard(
                  population: pop,
                  campusTotal: state.totalCampusStudents,
                  onTap: () => _openProgramRosterSheet(context, pop),
                ),
              )
            else
              ...state.requests.map(
                (req) => _AdminRequestActionCard(request: req),
              ),

            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  void _openProgramRosterSheet(
    BuildContext context,
    CoursePopulationModel population,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => _ProgramRosterBottomSheet(population: population),
    );
  }
}

class _PopulationBreakdownCard extends StatelessWidget {
  final CoursePopulationModel population;
  final int campusTotal;
  final VoidCallback onTap;

  const _PopulationBreakdownCard({
    required this.population,
    required this.campusTotal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ratio =
        campusTotal == 0 ? 0.0 : population.totalEnrolled / campusTotal;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${population.programCode} • ${population.programName}',
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${population.totalEnrolled} USNs',
                      maxLines: 1,
                      softWrap: false,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: AppColors.amaMaroon,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: Colors.grey[500],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8,
                  backgroundColor: AppColors.amaMaroonLight,
                  color: AppColors.amaMaroon,
                ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  population.programCode == 'SHS'
                      ? 'Grade 11: ${population.firstYear}  •  Grade 12: ${population.secondYear}'
                      : '1st Yr: ${population.firstYear}  •  2nd Yr: ${population.secondYear}  •  3rd Yr: ${population.thirdYear}  •  4th Yr: ${population.fourthYear}',
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(fontSize: 11.5, color: Colors.grey[700]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgramRosterBottomSheet extends StatefulWidget {
  final CoursePopulationModel population;

  const _ProgramRosterBottomSheet({required this.population});

  @override
  State<_ProgramRosterBottomSheet> createState() =>
      _ProgramRosterBottomSheetState();
}

class _ProgramRosterBottomSheetState extends State<_ProgramRosterBottomSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<({String usn, String name, String level, String status})>
      _sampleRecordsForProgram(String code) {
    switch (code) {
      case 'BSIT':
        return const [
          (
            usn: '23001122334',
            name: 'Juan Dela Cruz',
            level: '3rd Year • BSIT 3A',
            status: 'Cleared',
          ),
          (
            usn: '23009988776',
            name: 'Sarah Delos Reyes',
            level: '3rd Year • BSIT 3A',
            status: 'Cleared',
          ),
          (
            usn: '23004455667',
            name: 'Miguelito Torres',
            level: '2nd Year • BSIT 2B',
            status: 'Cleared',
          ),
          (
            usn: '24001199228',
            name: 'Angela Bautista',
            level: '1st Year • BSIT 1A',
            status: 'Cleared',
          ),
        ];
      case 'BSCS':
        return const [
          (
            usn: '23007711223',
            name: 'Rafael Mendoza',
            level: '3rd Year • BSCS 3A',
            status: 'Cleared',
          ),
          (
            usn: '22003344551',
            name: 'Clarissa Villanueva',
            level: '4th Year • BSCS 4A',
            status: 'Cleared',
          ),
          (
            usn: '24005566112',
            name: 'Joshua Navarro',
            level: '1st Year • BSCS 1A',
            status: 'Cleared',
          ),
        ];
      case 'BSCpE':
        return const [
          (
            usn: '23006622119',
            name: 'Patricia Gomez',
            level: '3rd Year • BSCpE 3A',
            status: 'Cleared',
          ),
          (
            usn: '22008811440',
            name: 'Kevin Macapagal',
            level: '4th Year • BSCpE 4A',
            status: 'Cleared',
          ),
        ];
      case 'SHS':
        return const [
          (
            usn: '25001100221',
            name: 'Sophia Marie Cruz',
            level: 'Grade 12 • ICT-A',
            status: 'Cleared',
          ),
          (
            usn: '26002211334',
            name: 'Daniel Evangelista',
            level: 'Grade 11 • STEM-B',
            status: 'Cleared',
          ),
        ];
      default:
        return const [
          (
            usn: '23003311990',
            name: 'Camille Soriano',
            level: '3rd Year • BSA 3A',
            status: 'Cleared',
          ),
          (
            usn: '24007788991',
            name: 'Lorenzo Ramos',
            level: '2nd Year • BSBA 2A',
            status: 'Cleared',
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final pop = widget.population;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final records = _sampleRecordsForProgram(pop.programCode).where((r) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return r.usn.contains(q) ||
          r.name.toLowerCase().contains(q) ||
          r.level.toLowerCase().contains(q);
    }).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.68,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${pop.programCode} • ${pop.programName}',
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${pop.totalEnrolled} Verified Active USNs • Trimester 2',
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.amaMaroon,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _searchCtrl,
                onChanged: (val) => setState(() => _query = val.trim()),
                decoration: InputDecoration(
                  hintText: 'Search 11-digit USN or student name...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  isDense: true,
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: records.isEmpty
                    ? Center(
                        child: Text(
                          'No matching USN found for "$_query"',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      )
                    : ListView.separated(
                        itemCount: records.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, index) {
                          final student = records[index];
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey[200]!),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: AppColors.amaMaroonLight,
                                  child: Text(
                                    student.name[0],
                                    style: const TextStyle(
                                      color: AppColors.amaMaroon,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          student.name,
                                          maxLines: 1,
                                          softWrap: false,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          'USN: ${student.usn} • ${student.level}',
                                          maxLines: 1,
                                          softWrap: false,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F5E9),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      student.status,
                                      maxLines: 1,
                                      softWrap: false,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.successGreen,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminRequestActionCard extends StatelessWidget {
  final DocumentRequestModel request;
  const _AdminRequestActionCard({required this.request});

  @override
  Widget build(BuildContext context) {
    final nextActionLabel = switch (request.status) {
      RequestStatus.submitted => 'Mark Processing',
      RequestStatus.processing => 'Mark Ready for Pickup',
      RequestStatus.readyForPickup => 'Confirm Claimed',
      RequestStatus.claimed => 'Completed',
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
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${request.studentName} (${request.program})',
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  request.referenceCode,
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.amaMaroon,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'USN: ${request.studentUsn} • ${request.documentType}',
              maxLines: 1,
              softWrap: false,
              style: TextStyle(fontSize: 12.5, color: Colors.grey[700]),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Status: ${request.status.name.toUpperCase()}',
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.successGreen,
                    ),
                  ),
                ),
              ),
              if (request.status != RequestStatus.claimed) ...[
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => context
                      .read<RegistrarCubit>()
                      .advanceRequestStatus(request.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.amaMaroon,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      nextActionLabel,
                      maxLines: 1,
                      softWrap: false,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}