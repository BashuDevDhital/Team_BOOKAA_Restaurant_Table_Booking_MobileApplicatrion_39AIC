import 'package:flutter/material.dart';
import '../../Widgets/app_theme.dart';
import '../../Widgets/partner_widgets.dart';
import 'table_models.dart';

class AddEditTableScreen extends StatefulWidget {
  final RestaurantTable? tableToEdit;

  const AddEditTableScreen({
    super.key,
    this.tableToEdit,
  });

  @override
  State<AddEditTableScreen> createState() => _AddEditTableScreenState();
}

class _AddEditTableScreenState extends State<AddEditTableScreen> {
  late TextEditingController _nameController;
  late TextEditingController _notesController;

  int _capacity = 4;
  String _type = 'Standard';
  late String _sectionId;
  TableShape _shape = TableShape.square;
  bool _bookableOnline = true;

  final List<String> _types = [
    'Standard',
    'Booth',
    'Bar',
    'High-top',
    'Sofa',
  ];

  @override
  void initState() {
    super.initState();
    final repo = TableRepository.instance;
    final edit = widget.tableToEdit;

    _nameController = TextEditingController(
      text: edit != null ? edit.name : 'Table ${repo.totalCount + 1}',
    );
    _notesController = TextEditingController(
      text: edit?.notes ?? '',
    );

    _capacity = edit?.capacity ?? 4;
    _type = edit?.type ?? 'Standard';
    _sectionId = edit?.sectionId ??
        (repo.sections.isNotEmpty ? repo.sections.first.id : 'sec_1');
    _shape = edit?.shape ?? TableShape.square;
    _bookableOnline = edit?.bookableOnline ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Table name or number is required.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final repo = TableRepository.instance;

    // Check duplicate name
    final isDuplicate = repo.tables.any(
      (t) =>
          t.id != widget.tableToEdit?.id &&
          t.name.toLowerCase() == name.toLowerCase(),
    );

    if (isDuplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('A table named "$name" already exists.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    if (widget.tableToEdit == null) {
      // Create new
      final newTable = RestaurantTable(
        id: 'tbl_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        capacity: _capacity,
        type: _type,
        sectionId: _sectionId,
        shape: _shape,
        x: 100,
        y: 100,
        status: TableStatus.available,
        bookableOnline: _bookableOnline,
        notes: _notesController.text.trim(),
      );
      repo.addTable(newTable);
    } else {
      // Update
      final updated = widget.tableToEdit!.copyWith(
        name: name,
        capacity: _capacity,
        type: _type,
        sectionId: _sectionId,
        shape: _shape,
        bookableOnline: _bookableOnline,
        notes: _notesController.text.trim(),
      );
      repo.updateTable(updated);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Table "$name" saved successfully!'),
        backgroundColor: AppColors.availabilityGreen,
      ),
    );

    Navigator.pop(context);
  }

  void _handleDelete() {
    if (widget.tableToEdit == null) return;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Delete ${widget.tableToEdit!.name}?',
          style: AppTheme.dmSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textCharcoal,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this table?',
          style: AppTheme.dmSans(
            fontSize: 14,
            color: AppColors.mutedGray,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: AppTheme.dmSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedGray,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              TableRepository.instance.deleteTable(widget.tableToEdit!.id);
              Navigator.pop(context); // Exit screen
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Delete',
              style: AppTheme.dmSans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = TableRepository.instance;
    final isEditing = widget.tableToEdit != null;

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.textCharcoal,
                      size: 22,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    isEditing ? 'Edit Table' : 'Add Table',
                    style: AppTheme.dmSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  const PartnerPillHeader(),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Live Shape Preview Widget
                    Center(
                      child: PartnerCardContainer(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Text(
                              'Live Table Preview',
                              style: AppTheme.dmSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.mutedGray,
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Shape Box
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: _shape == TableShape.rectangle ? 140 : 90,
                              height: 90,
                              decoration: BoxDecoration(
                                color: TableStatus.available.tint,
                                shape: _shape == TableShape.round
                                    ? BoxShape.circle
                                    : BoxShape.rectangle,
                                borderRadius: _shape == TableShape.round
                                    ? null
                                    : BorderRadius.circular(16),
                                border: Border.all(
                                  color: TableStatus.available.color,
                                  width: 2.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _nameController.text.isEmpty
                                        ? 'Table 1'
                                        : _nameController.text,
                                    style: AppTheme.dmSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: TableStatus.available.color,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$_capacity seats',
                                    style: AppTheme.dmSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.mutedGray,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Table Form Fields
                    AppTextField(
                      label: 'Table Name or Number *',
                      hint: 'e.g. Table 1 or Booth A',
                      controller: _nameController,
                      onChanged: (_) => setState(() {}),
                    ),

                    const SizedBox(height: 18),

                    // Capacity Stepper
                    Text(
                      'Seating Capacity (1-20) *',
                      style: AppTheme.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline_rounded,
                                color: AppColors.burntOrange),
                            onPressed: _capacity > 1
                                ? () => setState(() => _capacity--)
                                : null,
                          ),
                          Text(
                            '$_capacity guests',
                            style: AppTheme.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline_rounded,
                                color: AppColors.burntOrange),
                            onPressed: _capacity < 20
                                ? () => setState(() => _capacity++)
                                : null,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Shape Selector Tiles
                    Text(
                      'Table Shape *',
                      style: AppTheme.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Row(
                      children: [
                        _ShapeTile(
                          shape: TableShape.round,
                          label: 'Round',
                          icon: Icons.circle_outlined,
                          isSelected: _shape == TableShape.round,
                          onTap: () =>
                              setState(() => _shape = TableShape.round),
                        ),
                        const SizedBox(width: 10),
                        _ShapeTile(
                          shape: TableShape.square,
                          label: 'Square',
                          icon: Icons.crop_square_rounded,
                          isSelected: _shape == TableShape.square,
                          onTap: () =>
                              setState(() => _shape = TableShape.square),
                        ),
                        const SizedBox(width: 10),
                        _ShapeTile(
                          shape: TableShape.rectangle,
                          label: 'Rectangle',
                          icon: Icons.rectangle_outlined,
                          isSelected: _shape == TableShape.rectangle,
                          onTap: () =>
                              setState(() => _shape = TableShape.rectangle),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Section Dropdown
                    Text(
                      'Floor Section *',
                      style: AppTheme.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _sectionId,
                          isExpanded: true,
                          style: AppTheme.dmSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textCharcoal,
                          ),
                          items: repo.sections.map((sec) {
                            return DropdownMenuItem(
                              value: sec.id,
                              child: Text(sec.name),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _sectionId = val);
                            }
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Table Type Dropdown
                    Text(
                      'Seating Type *',
                      style: AppTheme.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _type,
                          isExpanded: true,
                          style: AppTheme.dmSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textCharcoal,
                          ),
                          items: _types.map((t) {
                            return DropdownMenuItem(
                              value: t,
                              child: Text(t),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _type = val);
                            }
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Online Booking Switch
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Can be booked online',
                        style: AppTheme.dmSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                      subtitle: Text(
                        'Visible for online customer reservations',
                        style: AppTheme.dmSans(
                          fontSize: 12,
                          color: AppColors.mutedGray,
                        ),
                      ),
                      value: _bookableOnline,
                      activeThumbColor: AppColors.primaryOrange,
                      onChanged: (val) {
                        setState(() => _bookableOnline = val);
                      },
                    ),

                    const SizedBox(height: 18),

                    // Notes Field
                    AppTextField(
                      label: 'Notes / Internal Info (Optional)',
                      hint: 'e.g. Near window, priority for couples',
                      controller: _notesController,
                    ),

                    const SizedBox(height: 32),

                    PrimaryButton(
                      label: isEditing ? 'Save changes' : 'Save table',
                      onPressed: _handleSave,
                    ),

                    if (isEditing) ...[
                      const SizedBox(height: 16),
                      Center(
                        child: TextButton.icon(
                          onPressed: _handleDelete,
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.errorRed,
                            size: 20,
                          ),
                          label: Text(
                            'Delete table',
                            style: AppTheme.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.errorRed,
                            ),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShapeTile extends StatelessWidget {
  final TableShape shape;
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ShapeTile({
    required this.shape,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.softCreamCard : AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  isSelected ? AppColors.primaryOrange : AppColors.inputBorder,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected
                    ? AppColors.primaryOrange
                    : AppColors.textCharcoal,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTheme.dmSans(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: AppColors.textCharcoal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
