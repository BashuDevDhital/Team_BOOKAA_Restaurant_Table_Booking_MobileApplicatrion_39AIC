import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../repository/queue_repository.dart';
import '../../../viewmodel/partner/walk_in_view_model.dart';
import '../../Authenciation/Partner/partner_models.dart';
import '../../Authenciation/Partner/tables/table_models.dart';
import '../../Authenciation/Widgets/app_theme.dart';
import '../../Authenciation/Widgets/partner_widgets.dart';

class WalkInScreen extends StatelessWidget {
  const WalkInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<WalkInViewModel>(
      create: (context) => WalkInViewModel(
        queueRepository: context.read<QueueRepository>(),
      ),
      child: const _WalkInScreenContent(),
    );
  }
}

class _WalkInScreenContent extends StatefulWidget {
  const _WalkInScreenContent();

  @override
  State<_WalkInScreenContent> createState() => __WalkInScreenContentState();
}

class __WalkInScreenContentState extends State<_WalkInScreenContent> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WalkInViewModel>();
    final bestFit = vm.bestFitTable;
    final availableTables = vm.availableCompatibleTables;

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
                    'Add Walk-in',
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
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Guest Contact Fields (Optional)
                    AppTextField(
                      label: 'Customer Name (Optional)',
                      hint: 'e.g. Walk-in Guest / Aayush',
                      controller: _nameController,
                    ),
                    const SizedBox(height: 16),

                    AppTextField(
                      label: 'Phone Number (Optional)',
                      hint: '98XXXXXXXX',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                    ),

                    const SizedBox(height: 20),

                    // Party Size Stepper
                    Text(
                      'Party Size *',
                      style: AppTheme.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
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
                            onPressed: vm.partySize > 1
                                ? () => vm.setPartySize(vm.partySize - 1)
                                : null,
                          ),
                          Text(
                            '${vm.partySize} guests',
                            style: AppTheme.dmSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline_rounded,
                                color: AppColors.burntOrange),
                            onPressed: vm.partySize < 20
                                ? () => vm.setPartySize(vm.partySize + 1)
                                : null,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Stay Duration Chips (60 / 90 / 120 min)
                    Text(
                      'Estimated Stay Duration *',
                      style: AppTheme.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Row(
                      children: [60, 90, 120].map((d) {
                        final isSelected = vm.stayDurationMinutes == d;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: GestureDetector(
                              onTap: () => vm.setStayDuration(d),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primaryOrange
                                      : AppColors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primaryOrange
                                        : AppColors.inputBorder,
                                  ),
                                ),
                                child: Text(
                                  '$d mins',
                                  style: AppTheme.dmSans(
                                    fontSize: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: AppColors.textCharcoal,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 24),

                    // Table Suggestions Header
                    Text(
                      'Live Table Suggestions',
                      style: AppTheme.dmSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (availableTables.isEmpty) ...[
                      // No Table Free Banner
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.amberBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.amberText),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.event_seat_rounded,
                                    color: AppColors.amberText, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'No table free for ${vm.partySize} guests',
                                  style: AppTheme.dmSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.amberText,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'All compatible tables are currently occupied or reserved. Add party to the digital queue.',
                              style: AppTheme.dmSans(
                                fontSize: 13,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      // Table Suggestions List
                      ...availableTables.map((t) {
                        final isBest = bestFit?.id == t.id;
                        final isSelected = vm.selectedTable?.id == t.id;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: GestureDetector(
                            onTap: () => vm.setSelectedTable(t),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.softCreamCard
                                    : AppColors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryOrange
                                      : AppColors.inputBorder,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    t.shape == TableShape.round
                                        ? Icons.circle_outlined
                                        : Icons.crop_square_rounded,
                                    color: AppColors.burntOrange,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              t.name,
                                              style: AppTheme.dmSans(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.textCharcoal,
                                              ),
                                            ),
                                            if (isBest) ...[
                                              const SizedBox(width: 8),
                                              Container(
                                                padding: const EdgeInsets
                                                    .symmetric(
                                                    horizontal: 8, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color:
                                                      AppColors.availabilityGreen,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  'BEST FIT',
                                                  style: AppTheme.dmSans(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w900,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        Text(
                                          'Capacity: ${t.capacity} seats • ${t.type}',
                                          style: AppTheme.dmSans(
                                            fontSize: 12,
                                            color: AppColors.mutedGray,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Radio<String>(
                                    value: t.id,
                                    groupValue: vm.selectedTable?.id,
                                    activeColor: AppColors.primaryOrange,
                                    onChanged: (_) => vm.setSelectedTable(t),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],

                    const SizedBox(height: 32),

                    // Action Buttons
                    if (availableTables.isNotEmpty) ...[
                      PrimaryButton(
                        label: 'Seat guests now',
                        onPressed: () async {
                          final ok = await vm.seatGuestsNow(
                            name: _nameController.text,
                            phone: _phoneController.text,
                          );
                          if (context.mounted && ok) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Guests seated at ${vm.selectedTable?.name ?? bestFit?.name}!'),
                                backgroundColor: AppColors.availabilityGreen,
                              ),
                            );
                            Navigator.pop(context);
                          }
                        },
                      ),
                    ] else ...[
                      PrimaryButton(
                        label: 'Join the queue instead',
                        onPressed: () async {
                          final ok = await vm.joinQueueInstead(
                            name: _nameController.text,
                            phone: _phoneController.text,
                          );
                          if (context.mounted && ok) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Party added to digital queue!'),
                                backgroundColor: AppColors.amberText,
                              ),
                            );
                            Navigator.pop(context);
                          }
                        },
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
