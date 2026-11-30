import 'package:flutter/material.dart';
import '../../Widgets/app_theme.dart';
import '../../Widgets/partner_widgets.dart';
import 'add_edit_table_screen.dart';
import 'floor_plan_view.dart';
import 'table_detail_sheet.dart';
import 'table_models.dart';

class TablesScreen extends StatefulWidget {
  const TablesScreen({super.key});

  @override
  State<TablesScreen> createState() => _TablesScreenState();
}

class _TablesScreenState extends State<TablesScreen> {
  int _viewMode = 0; // 0 = List, 1 = Floor plan
  String _selectedSectionId = 'all'; // 'all' or section id
  TableStatus? _selectedStatusFilter;

  @override
  void initState() {
    super.initState();
    TableRepository.instance.addListener(_onRepoChange);
  }

  @override
  void dispose() {
    TableRepository.instance.removeListener(_onRepoChange);
    super.dispose();
  }

  void _onRepoChange() {
    if (mounted) setState(() {});
  }

  void _showManageSectionsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _ManageSectionsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = TableRepository.instance;

    // Filter tables
    List<RestaurantTable> filteredTables = repo.tables;

    if (_selectedSectionId != 'all') {
      filteredTables =
          filteredTables.where((t) => t.sectionId == _selectedSectionId).toList();
    }

    if (_selectedStatusFilter != null) {
      filteredTables = filteredTables
          .where((t) => t.status == _selectedStatusFilter)
          .toList();
    }

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryOrange,
        foregroundColor: AppColors.textCharcoal,
        elevation: 2,
        icon: const Icon(Icons.add_rounded, color: AppColors.textCharcoal),
        label: Text(
          'Add table',
          style: AppTheme.dmSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textCharcoal,
          ),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditTableScreen(),
            ),
          );
        },
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const PartnerPillHeader(),
                          const SizedBox(height: 6),
                          Text(
                            'Tables',
                            style: AppTheme.dmSans(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.inputBorder),
                          ),
                          child: const Icon(
                            Icons.grid_view_rounded,
                            color: AppColors.burntOrange,
                            size: 20,
                          ),
                        ),
                        onPressed: _showManageSectionsSheet,
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Segmented Control (List | Floor plan)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _viewMode = 0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _viewMode == 0
                                    ? AppColors.softCreamCard
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'List',
                                style: AppTheme.dmSans(
                                  fontSize: 14,
                                  fontWeight: _viewMode == 0
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: _viewMode == 0
                                      ? AppColors.burntOrange
                                      : AppColors.mutedGray,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _viewMode = 1),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _viewMode == 1
                                    ? AppColors.softCreamCard
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Floor plan',
                                style: AppTheme.dmSans(
                                  fontSize: 14,
                                  fontWeight: _viewMode == 1
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: _viewMode == 1
                                      ? AppColors.burntOrange
                                      : AppColors.mutedGray,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Section Chips Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        _SectionChip(
                          label: 'All Sections',
                          isSelected: _selectedSectionId == 'all',
                          onTap: () =>
                              setState(() => _selectedSectionId = 'all'),
                        ),
                        ...repo.sections.map((sec) {
                          return _SectionChip(
                            label: sec.name,
                            isSelected: _selectedSectionId == sec.id,
                            onTap: () =>
                                setState(() => _selectedSectionId = sec.id),
                          );
                        }),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Status Filter Chips Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        _StatusFilterChip(
                          label: 'All (${repo.totalCount})',
                          isSelected: _selectedStatusFilter == null,
                          color: AppColors.textCharcoal,
                          onTap: () =>
                              setState(() => _selectedStatusFilter = null),
                        ),
                        ...TableStatus.values.map((status) {
                          final count = repo.countByStatus(status);
                          return _StatusFilterChip(
                            label: '${status.label} ($count)',
                            isSelected: _selectedStatusFilter == status,
                            color: status.color,
                            onTap: () => setState(
                                () => _selectedStatusFilter = status),
                          );
                        }),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Compact Summary Strip
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.softCreamCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: Text(
                      '${repo.totalCount} tables • ${repo.availableCount} available • ${repo.occupiedCount} occupied/seated',
                      style: AppTheme.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.burntOrange,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),

            // Main Content Area
            Expanded(
              child: _viewMode == 1
                  ? FloorPlanView(activeSectionId: _selectedSectionId)
                  : _buildListView(filteredTables),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListView(List<RestaurantTable> tables) {
    if (tables.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.table_restaurant_outlined,
                size: 48,
                color: AppColors.mutedGray,
              ),
              const SizedBox(height: 12),
              Text(
                'No tables found',
                style: AppTheme.dmSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textCharcoal,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'No tables match the selected section or status filter.',
                style: AppTheme.dmSans(
                  fontSize: 13,
                  color: AppColors.mutedGray,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Add your first table',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddEditTableScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      );
    }

    final repo = TableRepository.instance;

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(left: 24, right: 24, top: 8, bottom: 80),
      itemCount: tables.length,
      itemBuilder: (context, index) {
        final table = tables[index];
        final section = repo.sections.firstWhere(
          (s) => s.id == table.sectionId,
          orElse: () => FloorSection(id: 'sec_1', name: 'Indoor'),
        );

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GestureDetector(
            onTap: () => showTableDetailSheet(context, table),
            child: PartnerCardContainer(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Shape Icon Circle
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: table.status.tint,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      table.shape == TableShape.round
                          ? Icons.circle_outlined
                          : table.shape == TableShape.square
                              ? Icons.crop_square_rounded
                              : Icons.rectangle_outlined,
                      color: table.status.color,
                      size: 22,
                    ),
                  ),

                  const SizedBox(width: 14),

                  // Table Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          table.name,
                          style: AppTheme.dmSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textCharcoal,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Seats ${table.capacity} • ${section.name} • ${table.type}',
                          style: AppTheme.dmSans(
                            fontSize: 12,
                            color: AppColors.mutedGray,
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Online Booking Indicator
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: table.bookableOnline
                                    ? AppColors.availabilityGreen
                                    : AppColors.mutedGray,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              table.bookableOnline
                                  ? 'Online booking'
                                  : 'Walk-in only',
                              style: AppTheme.dmSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: table.bookableOnline
                                    ? AppColors.availabilityGreen
                                    : AppColors.mutedGray,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Status Chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: table.status.tint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      table.status.label,
                      style: AppTheme.dmSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: table.status.color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SectionChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.softCreamCard : AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? AppColors.primaryOrange
                  : AppColors.inputBorder,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            style: AppTheme.dmSans(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppColors.burntOrange : AppColors.textCharcoal,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _StatusFilterChip({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected ? color : color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: AppTheme.dmSans(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: isSelected ? Colors.white : color,
            ),
          ),
        ),
      ),
    );
  }
}

class _ManageSectionsSheet extends StatefulWidget {
  const _ManageSectionsSheet();

  @override
  State<_ManageSectionsSheet> createState() => _ManageSectionsSheetState();
}

class _ManageSectionsSheetState extends State<_ManageSectionsSheet> {
  final _addSectionController = TextEditingController();

  final List<String> _suggestions = [
    'Indoor',
    'Outdoor',
    'Rooftop',
    'Private Dining',
  ];

  @override
  void dispose() {
    _addSectionController.dispose();
    super.dispose();
  }

  void _handleAddSection([String? name]) {
    final secName = name ?? _addSectionController.text.trim();
    if (secName.isEmpty) return;

    TableRepository.instance.addSection(secName);
    _addSectionController.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final repo = TableRepository.instance;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.inputBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Manage Floor Sections',
            style: AppTheme.dmSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Organize your tables by restaurant section (e.g. Indoor, Outdoor).',
            style: AppTheme.dmSans(
              fontSize: 13,
              color: AppColors.mutedGray,
            ),
          ),

          const SizedBox(height: 16),

          // Current Sections List
          ...List.generate(repo.sections.length, (idx) {
            final sec = repo.sections[idx];
            final tableCount =
                repo.tables.where((t) => t.sectionId == sec.id).length;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.inputBorder),
              ),
              child: Row(
                children: [
                  const Icon(Icons.layers_rounded,
                      color: AppColors.burntOrange, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sec.name,
                          style: AppTheme.dmSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textCharcoal,
                          ),
                        ),
                        Text(
                          '$tableCount tables in this section',
                          style: AppTheme.dmSans(
                            fontSize: 12,
                            color: AppColors.mutedGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: AppColors.errorRed, size: 20),
                    onPressed: () {
                      final success = repo.deleteSection(sec.id);
                      if (!success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Cannot delete "${sec.name}" while it contains $tableCount tables.'),
                            backgroundColor: AppColors.errorRed,
                          ),
                        );
                      } else {
                        setState(() {});
                      }
                    },
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 16),

          // Add New Section Input
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Add New Section',
                  hint: 'Section name',
                  controller: _addSectionController,
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(top: 26),
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => _handleAddSection(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryOrange,
                      foregroundColor: AppColors.textCharcoal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'Add',
                      style: AppTheme.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Suggestion Chips
          Text(
            'Quick Suggestions:',
            style: AppTheme.dmSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedGray,
            ),
          ),
          const SizedBox(height: 6),

          Wrap(
            spacing: 8,
            children: _suggestions.map((sug) {
              return GestureDetector(
                onTap: () => _handleAddSection(sug),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.softCreamCard,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Text(
                    '+ $sug',
                    style: AppTheme.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.burntOrange,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
