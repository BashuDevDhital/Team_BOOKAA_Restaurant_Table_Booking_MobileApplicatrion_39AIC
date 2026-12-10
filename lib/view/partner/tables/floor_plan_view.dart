import 'package:flutter/material.dart';
import '../../../app_theme.dart';
import 'add_edit_table_screen.dart';
import 'table_detail_sheet.dart';
import '../../../model/partner/table_models.dart';

class FloorPlanView extends StatefulWidget {
  final String activeSectionId;

  const FloorPlanView({
    super.key,
    required this.activeSectionId,
  });

  @override
  State<FloorPlanView> createState() => _FloorPlanViewState();
}

class _FloorPlanViewState extends State<FloorPlanView> {
  bool _isEditing = false;
  String? _selectedTableId;
  final Map<String, Offset> _draggedPositions = {};

  @override
  void initState() {
    super.initState();
    _resetPositions();
  }

  @override
  void didUpdateWidget(covariant FloorPlanView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeSectionId != widget.activeSectionId) {
      _resetPositions();
    }
  }

  void _resetPositions() {
    _draggedPositions.clear();
    for (var t in TableRepository.instance.tables) {
      _draggedPositions[t.id] = Offset(t.x, t.y);
    }
  }

  void _startEditing() {
    _resetPositions();
    setState(() {
      _isEditing = true;
      _selectedTableId = null;
    });
  }

  void _cancelEditing() {
    if (_hasUnsavedChanges()) {
      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Discard Changes?',
            style: AppTheme.dmSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          content: Text(
            'Are you sure you want to discard unsaved floor plan layout changes?',
            style: AppTheme.dmSans(
              fontSize: 14,
              color: AppColors.mutedGray,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Keep editing',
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
                _resetPositions();
                setState(() {
                  _isEditing = false;
                  _selectedTableId = null;
                });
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
                'Discard',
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
    } else {
      setState(() {
        _isEditing = false;
        _selectedTableId = null;
      });
    }
  }

  bool _hasUnsavedChanges() {
    for (var t in TableRepository.instance.tables) {
      final pos = _draggedPositions[t.id];
      if (pos != null && (pos.dx != t.x || pos.dy != t.y)) {
        return true;
      }
    }
    return false;
  }

  void _savePositions() {
    TableRepository.instance.savePositions(_draggedPositions);
    setState(() {
      _isEditing = false;
      _selectedTableId = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Floor plan layout saved successfully!'),
        backgroundColor: AppColors.availabilityGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = TableRepository.instance;

    if (widget.activeSectionId == 'all') {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.softCreamCard,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.layers_rounded,
                  size: 32,
                  color: AppColors.primaryOrange,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Select a Section',
                style: AppTheme.dmSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textCharcoal,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Select a specific section above (Indoor, Outdoor, or Rooftop) to view or edit its floor plan layout.',
                style: AppTheme.dmSans(
                  fontSize: 13,
                  color: AppColors.mutedGray,
                  height: 1.35,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final sectionTables =
        repo.tables.where((t) => t.sectionId == widget.activeSectionId).toList();

    final canvasWidth = 340.0;
    final canvasHeight = 360.0;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(left: 24, right: 24, top: 4, bottom: 80),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isEditing ? 'Editing Floor Layout' : 'Floor Canvas',
                style: AppTheme.dmSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textCharcoal,
                ),
              ),
              if (!_isEditing)
                OutlinedButton.icon(
                  onPressed: _startEditing,
                  icon: const Icon(Icons.edit_rounded,
                      size: 16, color: AppColors.burntOrange),
                  label: Text(
                    'Edit layout',
                    style: AppTheme.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.burntOrange,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.burntOrange),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    TextButton(
                      onPressed: _cancelEditing,
                      child: Text(
                        'Cancel',
                        style: AppTheme.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.mutedGray,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    ElevatedButton(
                      onPressed: _savePositions,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryOrange,
                        foregroundColor: AppColors.textCharcoal,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Save layout',
                        style: AppTheme.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),

          const SizedBox(height: 12),

          Container(
            width: canvasWidth,
            height: canvasHeight,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: _isEditing
                    ? AppColors.primaryOrange
                    : AppColors.inputBorder,
                width: _isEditing ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  CustomPaint(
                    size: Size(canvasWidth, canvasHeight),
                    painter: _GridPainter(isEditing: _isEditing),
                  ),

                  if (!_isEditing)
                    InteractiveViewer(
                      boundaryMargin: const EdgeInsets.all(20),
                      minScale: 0.8,
                      maxScale: 2.5,
                      child: Stack(
                        children: sectionTables.map((table) {
                          final pos =
                              _draggedPositions[table.id] ?? Offset(table.x, table.y);
                          return Positioned(
                            left: pos.dx,
                            top: pos.dy,
                            child: GestureDetector(
                              onTap: () => showTableDetailSheet(context, table),
                              child: _TableShapeBox(table: table),
                            ),
                          );
                        }).toList(),
                      ),
                    )
                  else
                    Stack(
                      children: sectionTables.map((table) {
                        final pos =
                            _draggedPositions[table.id] ?? Offset(table.x, table.y);
                        final isSelected = _selectedTableId == table.id;

                        return Positioned(
                          left: pos.dx,
                          top: pos.dy,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedTableId = table.id;
                              });
                            },
                            onPanUpdate: (details) {
                              setState(() {
                                _selectedTableId = table.id;
                                double rawX = pos.dx + details.delta.dx;
                                double rawY = pos.dy + details.delta.dy;

                                double snappedX = (rawX / 20.0).round() * 20.0;
                                double snappedY = (rawY / 20.0).round() * 20.0;

                                snappedX =
                                    snappedX.clamp(10.0, canvasWidth - 100.0);
                                snappedY =
                                    snappedY.clamp(10.0, canvasHeight - 100.0);

                                _draggedPositions[table.id] =
                                    Offset(snappedX, snappedY);
                              });
                            },
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isSelected)
                                  _TableFloatingToolbar(
                                    table: table,
                                    onShapeChanged: (newShape) {
                                      setState(() {
                                        table.shape = newShape;
                                      });
                                      repo.updateTable(table);
                                    },
                                    onEdit: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              AddEditTableScreen(
                                                  tableToEdit: table),
                                        ),
                                      );
                                    },
                                    onDelete: () {
                                      repo.deleteTable(table.id);
                                      setState(() {
                                        _selectedTableId = null;
                                      });
                                    },
                                  ),
                                Container(
                                  decoration: isSelected
                                      ? BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.primaryOrange
                                                  .withValues(alpha: 0.4),
                                              blurRadius: 8,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                        )
                                      : null,
                                  child: _TableShapeBox(table: table),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          Wrap(
            spacing: 12,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: TableStatus.values.map((s) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: s.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    s.label,
                    style: AppTheme.dmSans(
                      fontSize: 11,
                      color: AppColors.mutedGray,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final bool isEditing;

  _GridPainter({required this.isEditing});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isEditing
          ? AppColors.primaryOrange.withValues(alpha: 0.15)
          : AppColors.inputBorder.withValues(alpha: 0.5)
      ..strokeWidth = 1.0;

    const spacing = 20.0;

    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TableShapeBox extends StatelessWidget {
  final RestaurantTable table;

  const _TableShapeBox({required this.table});

  @override
  Widget build(BuildContext context) {
    final width = table.shape == TableShape.rectangle ? 110.0 : 80.0;
    final height = 80.0;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: table.status.tint,
        shape: table.shape == TableShape.round
            ? BoxShape.circle
            : BoxShape.rectangle,
        borderRadius:
            table.shape == TableShape.round ? null : BorderRadius.circular(16),
        border: Border.all(
          color: table.status.color,
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            table.name,
            style: AppTheme.dmSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: table.status.color,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            '${table.capacity} seats',
            style: AppTheme.dmSans(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedGray,
            ),
          ),
        ],
      ),
    );
  }
}

class _TableFloatingToolbar extends StatelessWidget {
  final RestaurantTable table;
  final ValueChanged<TableShape> onShapeChanged;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TableFloatingToolbar({
    required this.table,
    required this.onShapeChanged,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(4),
            icon: const Icon(Icons.circle_outlined,
                size: 16, color: Colors.white),
            onPressed: () => onShapeChanged(TableShape.round),
          ),
          IconButton(
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(4),
            icon: const Icon(Icons.crop_square_rounded,
                size: 16, color: Colors.white),
            onPressed: () => onShapeChanged(TableShape.square),
          ),
          IconButton(
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(4),
            icon: const Icon(Icons.rectangle_outlined,
                size: 16, color: Colors.white),
            onPressed: () => onShapeChanged(TableShape.rectangle),
          ),
          const SizedBox(width: 4),
          IconButton(
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(4),
            icon: const Icon(Icons.edit_rounded,
                size: 16, color: AppColors.primaryOrange),
            onPressed: onEdit,
          ),
          IconButton(
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(4),
            icon: const Icon(Icons.delete_outline_rounded,
                size: 16, color: AppColors.errorRed),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
