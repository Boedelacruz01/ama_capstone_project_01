import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../cubit/registrar_cubit.dart';
import '../models/registrar_models.dart';
import 'student_directory_screen.dart';

class AdminPopulationView extends StatelessWidget {
  final bool isFacultyReadOnly;

  const AdminPopulationView({super.key, this.isFacultyReadOnly = false});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegistrarCubit, RegistrarState>(
      builder: (context, state) {
        final displayedPopulations = isFacultyReadOnly
            ? state.populations
                  .where(
                    (p) => ['BSIT', 'BSCS', 'BSCpE'].contains(p.programCode),
                  )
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

            if (!isFacultyReadOnly) ...[
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.manage_accounts_outlined,
                    color: AppColors.amaMaroon,
                  ),
                  title: const Text('Approved Student Directory'),
                  subtitle: const Text(
                    'Add, update, deactivate, or remove approved USNs',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const StudentDirectoryScreen(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Registrar-only tools for population, requests, and clearance.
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
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Clearance (${state.clearanceItems.length})',
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                      ),
                      selected: state.adminSubTab == 2,
                      showCheckmark: false,
                      selectedColor: AppColors.amaMaroon,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: state.adminSubTab == 2
                            ? Colors.white
                            : Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) =>
                          context.read<RegistrarCubit>().setAdminSubTab(2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],

            if (!isFacultyReadOnly && state.adminSubTab == 0)
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: () => _showPopulationDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add program'),
                ),
              ),

            if (isFacultyReadOnly || state.adminSubTab == 0)
              ...displayedPopulations.map(
                (pop) => _PopulationBreakdownCard(
                  population: pop,
                  campusTotal: state.totalCampusStudents,
                  isReadOnly: isFacultyReadOnly,
                  onTap: () => _openProgramRosterSheet(context, pop),
                  onEdit: () => _showPopulationDialog(context, pop),
                  onDelete: () => _deletePopulation(context, pop),
                ),
              )
            else if (state.adminSubTab == 1)
              ...state.requests.map(
                (req) => _AdminRequestActionCard(request: req),
              )
            else ...[
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: () => _showClearanceDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add clearance'),
                ),
              ),
              ...state.clearanceItems.map(
                (item) => _ClearanceAdminCard(
                  item: item,
                  onEdit: () => _showClearanceDialog(context, item),
                  onDelete: () => _deleteClearance(context, item),
                ),
              ),
            ],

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

  Future<void> _showPopulationDialog(
    BuildContext context, [
    CoursePopulationModel? population,
  ]) async {
    final formKey = GlobalKey<FormState>();
    final codeController = TextEditingController(
      text: population?.programCode ?? '',
    );
    final nameController = TextEditingController(
      text: population?.programName ?? '',
    );
    final yearControllers = [
      TextEditingController(text: '${population?.firstYear ?? 0}'),
      TextEditingController(text: '${population?.secondYear ?? 0}'),
      TextEditingController(text: '${population?.thirdYear ?? 0}'),
      TextEditingController(text: '${population?.fourthYear ?? 0}'),
    ];
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          population == null ? 'Add program population' : 'Edit population',
        ),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: codeController,
                  enabled: population == null,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(labelText: 'Program code'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a program code.'
                      : null,
                ),
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Program name'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a program name.'
                      : null,
                ),
                for (var index = 0; index < yearControllers.length; index++)
                  TextFormField(
                    controller: yearControllers[index],
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: index < 2 && codeController.text == 'SHS'
                          ? 'Grade ${11 + index} count'
                          : 'Year ${index + 1} count',
                    ),
                    validator: (value) => int.tryParse(value ?? '') == null
                        ? 'Enter a valid non-negative count.'
                        : null,
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final item = CoursePopulationModel(
                programCode: codeController.text.trim().toUpperCase(),
                programName: nameController.text.trim(),
                firstYear: int.parse(yearControllers[0].text),
                secondYear: int.parse(yearControllers[1].text),
                thirdYear: int.parse(yearControllers[2].text),
                fourthYear: int.parse(yearControllers[3].text),
              );
              final saved = await context.read<RegistrarCubit>().savePopulation(
                item,
              );
              if (saved && dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    codeController.dispose();
    nameController.dispose();
    for (final controller in yearControllers) {
      controller.dispose();
    }
  }

  Future<void> _deletePopulation(
    BuildContext context,
    CoursePopulationModel population,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete population?'),
        content: Text(
          'Remove ${population.programName} from the population list?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<RegistrarCubit>().deletePopulation(
        population.programCode,
      );
    }
  }

  Future<void> _showClearanceDialog(
    BuildContext context, [
    ClearanceItemModel? existing,
  ]) async {
    final formKey = GlobalKey<FormState>();
    final usnController = TextEditingController(text: existing?.studentUsn);
    final officeController = TextEditingController(text: existing?.officeName);
    final remarksController = TextEditingController(text: existing?.remarks);
    var isCleared = existing?.isCleared ?? false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? 'Add clearance record' : 'Edit clearance',
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: usnController,
                    enabled: existing == null,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ],
                    decoration: const InputDecoration(labelText: 'Student USN'),
                    validator: (value) =>
                        value == null ||
                            !RegExp(r'^\d{11}$').hasMatch(value.trim())
                        ? 'Enter an 11-digit USN.'
                        : null,
                  ),
                  TextFormField(
                    controller: officeController,
                    decoration: const InputDecoration(labelText: 'Office'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter an office name.'
                        : null,
                  ),
                  TextFormField(
                    controller: remarksController,
                    decoration: const InputDecoration(labelText: 'Remarks'),
                    maxLines: 2,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Cleared'),
                    value: isCleared,
                    onChanged: (value) =>
                        setDialogState(() => isCleared = value),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final item = ClearanceItemModel(
                  id: existing?.id ?? '',
                  studentUid: existing?.studentUid ?? '',
                  studentUsn: usnController.text.trim(),
                  officeName: officeController.text.trim(),
                  remarks: remarksController.text.trim(),
                  isCleared: isCleared,
                );
                final saved = await context
                    .read<RegistrarCubit>()
                    .saveClearance(item);
                if (saved && dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    usnController.dispose();
    officeController.dispose();
    remarksController.dispose();
  }

  Future<void> _deleteClearance(
    BuildContext context,
    ClearanceItemModel item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete clearance record?'),
        content: Text(
          '${item.officeName} clearance for ${item.studentUsn} will be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<RegistrarCubit>().deleteClearance(item.id);
    }
  }
}

class _PopulationBreakdownCard extends StatelessWidget {
  final CoursePopulationModel population;
  final int campusTotal;
  final bool isReadOnly;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PopulationBreakdownCard({
    required this.population,
    required this.campusTotal,
    required this.isReadOnly,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = campusTotal == 0
        ? 0.0
        : population.totalEnrolled / campusTotal;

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
                  if (isReadOnly)
                    Icon(Icons.chevron_right, size: 18, color: Colors.grey[500])
                  else ...[
                    IconButton(
                      tooltip: 'Edit population',
                      visualDensity: VisualDensity.compact,
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 18),
                    ),
                    IconButton(
                      tooltip: 'Delete population',
                      visualDensity: VisualDensity.compact,
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline, size: 18),
                    ),
                  ],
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

class _ClearanceAdminCard extends StatelessWidget {
  const _ClearanceAdminCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final ClearanceItemModel item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          item.isCleared ? Icons.check_circle : Icons.pending_actions,
          color: item.isCleared ? AppColors.successGreen : Colors.orange[800],
        ),
        title: Text('${item.officeName} • ${item.studentUsn}'),
        subtitle: Text(
          item.remarks.isEmpty
              ? (item.isCleared ? 'Cleared' : 'Pending')
              : item.remarks,
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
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

  @override
  Widget build(BuildContext context) {
    final pop = widget.population;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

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
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .where('department', isEqualTo: pop.programCode)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Could not load student roster: ${snapshot.error}',
                          style: TextStyle(color: Colors.red.shade800),
                        ),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final query = _query.toLowerCase();
                    final students = (snapshot.data?.docs ?? [])
                        .map((document) => document.data())
                        .where(
                          (student) =>
                              student['role'] == 'student' &&
                              student['isVerified'] == true,
                        )
                        .where((student) {
                          final usn =
                              student['usnOrEmployeeId'] as String? ?? '';
                          final name = student['fullName'] as String? ?? '';
                          final section =
                              student['sectionOrTitle'] as String? ?? '';
                          return query.isEmpty ||
                              usn.contains(query) ||
                              name.toLowerCase().contains(query) ||
                              section.toLowerCase().contains(query);
                        })
                        .toList(growable: false);
                    if (students.isEmpty) {
                      return Center(
                        child: Text(
                          query.isEmpty
                              ? 'No verified student accounts for ${pop.programCode}.'
                              : 'No matching USN found for "$_query"',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      );
                    }
                    return ListView.separated(
                      itemCount: students.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, index) {
                        final student = students[index];
                        final name =
                            student['fullName'] as String? ?? 'Student';
                        final usn =
                            student['usnOrEmployeeId'] as String? ?? 'N/A';
                        final section =
                            student['sectionOrTitle'] as String? ??
                            'Section N/A';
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
                                  name.isEmpty ? 'S' : name[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: AppColors.amaMaroon,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        name,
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
                                        'USN: $usn • $section',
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
                                    'Verified',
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
