import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:ecotaqa/config/theme.dart';
import 'package:ecotaqa/config/constants.dart';
import 'package:ecotaqa/l10n/app_localizations.dart';
import 'package:ecotaqa/providers/app_provider.dart';
import 'package:ecotaqa/models/bill.dart';
import 'package:ecotaqa/services/bill_meter_extraction_service.dart';

class BillScannerScreen extends StatefulWidget {
  const BillScannerScreen({super.key});

  @override
  State<BillScannerScreen> createState() => _BillScannerScreenState();
}

class _BillScannerScreenState extends State<BillScannerScreen> {
  String? _error;

  final BillMeterExtractionService _extractor = BillMeterExtractionService();

  // Meter readings
  final _previousMeterController = TextEditingController();
  final _currentMeterController = TextEditingController();

  // Manual entry controllers
  final _consumptionController = TextEditingController();
  final _amountController = TextEditingController();
  DateTime? _periodStart;
  DateTime? _periodEnd;

  void _updateConsumptionFromMeters() {
    final prev = int.tryParse(_previousMeterController.text);
    final cur = int.tryParse(_currentMeterController.text);
    if (prev == null || cur == null) return;

    final kwh = _extractor.computeMonthlyKwh(previous: prev, current: cur);
    if (kwh == null) {
      setState(() => _error = AppLocalizations.of(context)!.meterReadingError);
      return;
    }

    setState(() => _error = null);
    _consumptionController.text = kwh.toStringAsFixed(0);
  }

  Future<void> _saveBill() async {
    // Amount is always manual now
    if (_amountController.text.isEmpty) {
      setState(() => _error = AppLocalizations.of(context)!.enterBillAmount);
      return;
    }

    // Require consumption (calculated from meter or entered manually)
    if (_consumptionController.text.isEmpty) {
      setState(() => _error = AppLocalizations.of(context)!.enterConsumption);
      return;
    }

    if (_periodStart == null || _periodEnd == null) {
      setState(() => _error = AppLocalizations.of(context)!.selectBillingPeriod);
      return;
    }

    final provider = context.read<AppProvider>();

    final bill = Bill(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: BillType.electricity,
      billingPeriodStart: _periodStart!,
      billingPeriodEnd: _periodEnd!,
      consumptionKWh: double.parse(_consumptionController.text),
      amountJOD: double.parse(_amountController.text),
    );

    await provider.addBill(bill);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.savedSuccessfully),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Future<void> _selectDate(bool isStart) async {
    final initialDate = isStart 
        ? (_periodStart ?? DateTime.now().subtract(const Duration(days: 30)))
        : (_periodEnd ?? DateTime.now());
    
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.primaryGreen,
              surface: AppTheme.backgroundCard,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (date != null) {
      setState(() {
        if (isStart) {
          _periodStart = date;
        } else {
          _periodEnd = date;
        }
      });
    }
  }

  @override
  void dispose() {
    _previousMeterController.dispose();
    _currentMeterController.dispose();
    _consumptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.addBillTitle),
        backgroundColor: AppTheme.backgroundDark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHelperText(),
            const SizedBox(height: 16),

            if (_error != null) _buildErrorMessage(),

            const SizedBox(height: 24),

            _buildDataEntry(),
            const SizedBox(height: 24),
            GradientButton(
              text: AppLocalizations.of(context)!.saveMonth,
              icon: Icons.save,
              onPressed: _saveBill,
            ).animate().fadeIn().slideY(begin: 0.2),
          ],
        ),
      ),
    );
  }

  Widget _buildHelperText() {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Text(
        AppLocalizations.of(context)!.billHelperText,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: AppTheme.error.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.error),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.checkInputs,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.error,
                  ),
                ),
                Text(
                  _error ?? 'Please enter bill details manually',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataEntry() {
    final l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.monthDetails,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),

        TextField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l.billAmountJod,
            prefixIcon: const Icon(Icons.payments),
            suffixText: 'JOD',
          ),
        ),
        const SizedBox(height: 16),

        TextField(
          controller: _previousMeterController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l.previousMeterReading,
            prefixIcon: const Icon(Icons.history),
          ),
          onChanged: (_) => _updateConsumptionFromMeters(),
        ),
        const SizedBox(height: 16),

        TextField(
          controller: _currentMeterController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l.currentMeterReading,
            prefixIcon: const Icon(Icons.electric_meter),
          ),
          onChanged: (_) => _updateConsumptionFromMeters(),
        ),
        const SizedBox(height: 16),

        TextField(
          controller: _consumptionController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l.consumptionKwh,
            prefixIcon: const Icon(Icons.electric_bolt),
            suffixText: 'kWh',
          ),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: _buildDatePicker(
                label: l.periodStart,
                date: _periodStart,
                onTap: () => _selectDate(true),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildDatePicker(
                label: l.periodEnd,
                date: _periodEnd,
                onTap: () => _selectDate(false),
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1);
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppTheme.backgroundSurface,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, size: 20, color: AppTheme.textMuted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  Text(
                    date != null
                        ? '${date.day}/${date.month}/${date.year}'
                        : AppLocalizations.of(context)!.selectDate,
                    style: TextStyle(
                      color: date != null ? AppTheme.textPrimary : AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
