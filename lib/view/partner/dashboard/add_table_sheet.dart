import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app_theme.dart';
import '../../../viewmodel/partner/dashboard_view_model.dart';

class AddTableSheet extends StatefulWidget {
  const AddTableSheet({super.key});

  @override
  State<AddTableSheet> createState() => _AddTableSheetState();
}

class _AddTableSheetState extends State<AddTableSheet> {
  final _numberController = TextEditingController();
  final _seatsController = TextEditingController();

  String? _numberError;
  String? _seatsError;
  bool _isLoading = false;

  @override
  void dispose() {
    _numberController.dispose();
    _seatsController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    setState(() {
      _numberError = null;
      _seatsError = null;
    });

    final numberStr = _numberController.text.trim();
    final seatsStr = _seatsController.text.trim();

    if (numberStr.isEmpty) {
      setState(() => _numberError = 'Table number is required');
      return;
    }
    final numVal = int.tryParse(numberStr);
    if (numVal == null || numVal <= 0) {
      setState(() => _numberError = 'Enter a valid table number');
      return;
    }

    if (seatsStr.isEmpty) {
      setState(() => _seatsError = 'Number of seats is required');
      return;
    }
    final seatsVal = int.tryParse(seatsStr);
    if (seatsVal == null || seatsVal < 1 || seatsVal > 20) {
      setState(() => _seatsError = 'Seats must be between 1 and 20');
      return;
    }

    setState(() => _isLoading = true);

    final error =
        await context.read<DashboardViewModel>().addTable(numberStr, seatsStr);

    if (!mounted) return;

    if (error != null) {
      setState(() {
        _isLoading = false;
        if (error.contains('exists')) {
          _numberError = error;
        } else if (error.contains('Seats')) {
          _seatsError = error;
        } else {
          _numberError = error;
        }
      });
    } else {
      Navigator.pop(context, numVal);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.bgCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.inputBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Add table',
              style: AppTheme.dmSans(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textCharcoal,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Set table number and seating capacity.',
              style: AppTheme.inter(
                fontSize: 13,
                color: AppColors.mutedGray,
              ),
            ),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Table number',
              hint: 'e.g. 9',
              controller: _numberController,
              keyboardType: TextInputType.number,
              errorText: _numberError,
              onChanged: (_) {
                if (_numberError != null) setState(() => _numberError = null);
              },
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Seats',
              hint: 'e.g. 4',
              controller: _seatsController,
              keyboardType: TextInputType.number,
              helperText: _seatsError == null ? '1 to 20 seats' : null,
              errorText: _seatsError,
              onChanged: (_) {
                if (_seatsError != null) setState(() => _seatsError = null);
              },
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Add table',
              isLoading: _isLoading,
              onPressed: _handleSubmit,
            ),
          ],
        ),
      ),
    );
  }
}
