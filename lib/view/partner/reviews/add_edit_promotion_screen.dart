import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../model/partner/review_models.dart';
import '../../../repository/promotion_repository.dart';
import '../../../viewmodel/partner/promotions_view_model.dart';
import '../../Authenciation/Partner/partner_models.dart';
import '../../Authenciation/Widgets/app_theme.dart';
import '../../Authenciation/Widgets/partner_widgets.dart';

class AddEditPromotionScreen extends StatefulWidget {
  final Promotion? promotionToEdit;

  const AddEditPromotionScreen({super.key, this.promotionToEdit});

  @override
  State<AddEditPromotionScreen> createState() => _AddEditPromotionScreenState();
}

class _AddEditPromotionScreenState extends State<AddEditPromotionScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _valueController;
  late TextEditingController _minSpendController;
  late TextEditingController _minGuestsController;
  late TextEditingController _timeWindowController;
  late TextEditingController _limitController;

  PromotionType _type = PromotionType.percentage;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));
  List<String> _selectedDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  final List<String> _allDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    final p = widget.promotionToEdit;

    _titleController = TextEditingController(text: p?.title ?? '');
    _descController = TextEditingController(text: p?.description ?? '');
    _valueController =
        TextEditingController(text: p != null ? p.value.toInt().toString() : '20');
    _minSpendController =
        TextEditingController(text: p?.minSpend?.toString() ?? '');
    _minGuestsController =
        TextEditingController(text: p?.minGuests?.toString() ?? '');
    _timeWindowController =
        TextEditingController(text: p?.timeWindow ?? '');
    _limitController =
        TextEditingController(text: p?.usageLimit?.toString() ?? '50');

    if (p != null) {
      _type = p.type;
      _startDate = p.startDate;
      _endDate = p.endDate;
      _selectedDays = List.from(p.applicableDays);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _valueController.dispose();
    _minSpendController.dispose();
    _minGuestsController.dispose();
    _timeWindowController.dispose();
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );

    if (picked != null) {
      if (picked.end.isBefore(picked.start)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('End date must be after start date.'),
            backgroundColor: AppColors.errorRed,
          ),
        );
        return;
      }
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  void _handleSave(PromotionsViewModel vm) async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Promotion title is required.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final val = double.tryParse(_valueController.text.trim()) ?? 0;
    if (_type == PromotionType.percentage && (val < 1 || val > 100)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Percentage discount must be between 1% and 100%.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final newPromo = Promotion(
      id: widget.promotionToEdit?.id ??
          'PR-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: _descController.text.trim(),
      type: _type,
      value: val,
      startDate: _startDate,
      endDate: _endDate,
      minSpend: int.tryParse(_minSpendController.text.trim()),
      minGuests: int.tryParse(_minGuestsController.text.trim()),
      applicableDays: _selectedDays,
      timeWindow: _timeWindowController.text.trim().isEmpty
          ? null
          : _timeWindowController.text.trim(),
      usageLimit: int.tryParse(_limitController.text.trim()),
      usedCount: widget.promotionToEdit?.usedCount ?? 0,
      isActive: widget.promotionToEdit?.isActive ?? true,
    );

    final ok = await vm.savePromotion(newPromo, widget.promotionToEdit != null);
    if (mounted && ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Promotion saved successfully!'),
          backgroundColor: AppColors.availabilityGreen,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PromotionsViewModel>(
      create: (context) => PromotionsViewModel(
        repository: context.read<PromotionRepository>(),
      ),
      child: Consumer<PromotionsViewModel>(
        builder: (context, vm, child) {
          return Scaffold(
            backgroundColor: AppColors.bgCream,
            body: SafeArea(
              child: Column(
                children: [
                  // Top Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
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
                          widget.promotionToEdit != null
                              ? 'Edit Promotion'
                              : 'Create Offer',
                          style: AppTheme.dmSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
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
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Live Card Preview
                          PartnerCardContainer(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Live Offer Preview',
                                  style: AppTheme.dmSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.mutedGray,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryOrange,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        _type == PromotionType.percentage
                                            ? '${_valueController.text}% OFF'
                                            : 'Rs. ${_valueController.text} OFF',
                                        style: AppTheme.dmSans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.textCharcoal,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _titleController.text.isEmpty
                                            ? 'Offer Title Preview'
                                            : _titleController.text,
                                        style: AppTheme.dmSans(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textCharcoal,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          AppTextField(
                            label: 'Promotion Title *',
                            hint: 'e.g. Happy Hour Special',
                            controller: _titleController,
                            onChanged: (_) => setState(() {}),
                          ),

                          const SizedBox(height: 16),

                          AppTextField(
                            label: 'Description',
                            hint: 'Brief explanation for guests',
                            controller: _descController,
                          ),

                          const SizedBox(height: 18),

                          // Discount Type Toggle
                          Text(
                            'Discount Type *',
                            style: AppTheme.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 8),

                          Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(
                                      () => _type = PromotionType.percentage),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: _type == PromotionType.percentage
                                          ? AppColors.primaryOrange
                                          : AppColors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: _type == PromotionType.percentage
                                            ? AppColors.primaryOrange
                                            : AppColors.inputBorder,
                                      ),
                                    ),
                                    child: Text(
                                      'Percentage (%)',
                                      style: AppTheme.dmSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textCharcoal,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(
                                      () => _type = PromotionType.fixedAmount),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: _type == PromotionType.fixedAmount
                                          ? AppColors.primaryOrange
                                          : AppColors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: _type == PromotionType.fixedAmount
                                            ? AppColors.primaryOrange
                                            : AppColors.inputBorder,
                                      ),
                                    ),
                                    child: Text(
                                      'Fixed Amount (Rs.)',
                                      style: AppTheme.dmSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textCharcoal,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          AppTextField(
                            label: _type == PromotionType.percentage
                                ? 'Discount Percentage (%) *'
                                : 'Discount Amount (Rs.) *',
                            hint: _type == PromotionType.percentage
                                ? 'e.g. 20'
                                : 'e.g. 200',
                            controller: _valueController,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                          ),

                          const SizedBox(height: 18),

                          // Validity Dates
                          Text(
                            'Validity Period *',
                            style: AppTheme.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 8),

                          GestureDetector(
                            onTap: _pickDateRange,
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(18),
                                border:
                                    Border.all(color: AppColors.inputBorder),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${formatDate(_startDate)}  →  ${formatDate(_endDate)}',
                                    style: AppTheme.dmSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textCharcoal,
                                    ),
                                  ),
                                  const Icon(
                                    Icons.date_range_rounded,
                                    color: AppColors.burntOrange,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: AppTextField(
                                  label: 'Min Spend (Rs.)',
                                  hint: 'e.g. 1000',
                                  controller: _minSpendController,
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: AppTextField(
                                  label: 'Min Guests',
                                  hint: 'e.g. 4',
                                  controller: _minGuestsController,
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 18),

                          // Applicable Days Chips
                          Text(
                            'Applicable Days',
                            style: AppTheme.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 8),

                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _allDays.map((d) {
                              final isSelected = _selectedDays.contains(d);
                              return FilterChip(
                                selected: isSelected,
                                label: Text(d),
                                labelStyle: AppTheme.dmSans(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textCharcoal,
                                ),
                                selectedColor: AppColors.burntOrange,
                                backgroundColor: AppColors.softCreamCard,
                                onSelected: (sel) {
                                  setState(() {
                                    if (sel) {
                                      _selectedDays.add(d);
                                    } else {
                                      _selectedDays.remove(d);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 16),

                          AppTextField(
                            label: 'Happy Hour Time Window (Optional)',
                            hint: 'e.g. 4:00 PM - 7:00 PM',
                            controller: _timeWindowController,
                          ),

                          const SizedBox(height: 16),

                          AppTextField(
                            label: 'Usage Limit (Total Redemptions)',
                            hint: 'e.g. 50',
                            controller: _limitController,
                            keyboardType: TextInputType.number,
                          ),

                          const SizedBox(height: 28),

                          PrimaryButton(
                            label: widget.promotionToEdit != null
                                ? 'Save changes'
                                : 'Create promotion',
                            onPressed: () => _handleSave(vm),
                          ),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
