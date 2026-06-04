import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:ecotaqa/config/theme.dart';
import 'package:ecotaqa/l10n/app_localizations.dart';
import 'package:ecotaqa/models/home_profile.dart';
import 'package:ecotaqa/models/appliance.dart';
import 'package:ecotaqa/providers/app_provider.dart';

class AppliancesScreen extends StatefulWidget {
  const AppliancesScreen({super.key});

  @override
  State<AppliancesScreen> createState() => _AppliancesScreenState();
}

class _AppliancesScreenState extends State<AppliancesScreen> {
  Future<void> _addApplianceDialog(BuildContext context) async {
    final l = AppLocalizations.of(context)!;
    final nameController = TextEditingController();
    final wattageController = TextEditingController();
    final hoursController = TextEditingController();
    final qtyController = TextEditingController(text: '1');
    DateTime? installedAt;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l.addAppliance),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: l.applianceName,
                    hintText: l.applianceNameHint,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: wattageController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: l.wattageOptional,
                    hintText: l.wattageHint,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: hoursController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: l.hoursDayOptional,
                    hintText: l.hoursDayHint,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: qtyController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l.quantity,
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: installedAt ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setState(() => installedAt = picked);
                    }
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: l.installedDateOptional,
                      prefixIcon: const Icon(Icons.event),
                    ),
                    child: Text(
                      installedAt == null
                          ? l.selectDate
                          : '${installedAt!.day}/${installedAt!.month}/${installedAt!.year}',
                      style: TextStyle(
                        color: installedAt == null ? AppTheme.textMuted : AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );

    if (saved != true) return;

    final name = nameController.text.trim();
    if (name.isEmpty) return;

    final appliance = Appliance(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      installedAt: installedAt,
      wattage: double.tryParse(wattageController.text.trim()),
      hoursPerDay: double.tryParse(hoursController.text.trim()),
      quantity: int.tryParse(qtyController.text.trim()) ?? 1,
    );

    final provider = context.read<AppProvider>();
    final profile = provider.homeProfile;
    if (profile == null) return;

    final updated = profile.copyWith(
      appliances: [...profile.appliances, appliance],
    );

    await provider.saveHomeProfile(updated);
  }

  Future<void> _deleteAppliance(BuildContext context, String id) async {
    final provider = context.read<AppProvider>();
    final profile = provider.homeProfile;
    if (profile == null) return;

    final updated = profile.copyWith(
      appliances: profile.appliances.where((a) => a.id != id).toList(),
    );

    await provider.saveHomeProfile(updated);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.appliances),
        backgroundColor: AppTheme.backgroundDark,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addApplianceDialog(context),
        backgroundColor: AppTheme.primaryGreen,
        child: const Icon(Icons.add),
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          final HomeProfile? profile = provider.homeProfile;
          final appliances = profile?.appliances ?? const <Appliance>[];

          if (profile == null) {
            return Center(
              child: Text(l.createProfileFirst),
            );
          }

          if (appliances.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l.noAppliancesYet,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppTheme.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: appliances.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final a = appliances[index];
              final name = a.name;
              final qty = a.quantity;
              final wattage = a.wattage;
              final hours = a.hoursPerDay;
              final installed = a.installedAt;

              String subtitle = 'Qty: $qty';
              if (wattage != null && hours != null) {
                subtitle += ' • ${wattage.toStringAsFixed(0)}W • ${hours.toStringAsFixed(1)}h/day';
              } else if (wattage != null) {
                subtitle += ' • ${wattage.toStringAsFixed(0)}W';
              } else if (hours != null) {
                subtitle += ' • ${hours.toStringAsFixed(1)}h/day';
              }

              if (installed != null) {
                subtitle += ' • Installed ${installed.day}/${installed.month}/${installed.year}';
              }

              return GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(name),
                  subtitle: Text(subtitle),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    color: AppTheme.error,
                    onPressed: () => _deleteAppliance(context, a.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
