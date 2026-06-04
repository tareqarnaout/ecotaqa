import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:ecotaqa/config/theme.dart';
import 'package:ecotaqa/l10n/app_localizations.dart';
import 'package:ecotaqa/models/solar_calculation.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  String _selectedFilter = 'all';
  static const List<String> _filterKeys = ['all', 'solar', 'hvac', 'insulation', 'smart_home'];

  String _filterLabel(String key, AppLocalizations l10n) {
    switch (key) {
      case 'all': return l10n.filterAll;
      case 'solar': return l10n.filterSolar;
      case 'hvac': return l10n.filterHVAC;
      case 'insulation': return l10n.filterInsulation;
      case 'smart_home': return l10n.filterSmartHome;
      default: return key;
    }
  }

  // Build vendors with localized strings
  List<Vendor> _buildVendors(AppLocalizations l10n) {
    return [
      Vendor(
        id: '1',
        name: l10n.vendorName1,
        description: l10n.vendorDesc1,
        location: l10n.locationAmman,
        rating: 4.8,
        reviewCount: 124,
        phone: '+962 79 123 4567',
        email: 'info@jordansolar.jo',
        services: [l10n.serviceSolarPanels, l10n.serviceBatteryStorage, l10n.serviceMaintenance],
        isVerified: true,
      ),
      Vendor(
        id: '2',
        name: l10n.vendorName2,
        description: l10n.vendorDesc2,
        location: l10n.locationAmman,
        rating: 4.6,
        reviewCount: 89,
        phone: '+962 78 234 5678',
        services: [l10n.serviceSolarPanels, l10n.serviceWindTurbines, l10n.serviceHybridSystems],
        isVerified: true,
      ),
      Vendor(
        id: '3',
        name: l10n.vendorName3,
        description: l10n.vendorDesc3,
        location: l10n.locationIrbid,
        rating: 4.5,
        reviewCount: 67,
        phone: '+962 77 345 6789',
        services: [l10n.serviceSmartThermostats, l10n.serviceLedLighting, l10n.serviceHomeAutomation],
        isVerified: false,
      ),
      Vendor(
        id: '4',
        name: l10n.vendorName4,
        description: l10n.vendorDesc4,
        location: l10n.locationAmman,
        rating: 4.7,
        reviewCount: 156,
        phone: '+962 79 456 7890',
        services: [l10n.serviceAcInstallation, l10n.serviceAcMaintenance, l10n.serviceHeatPumps],
        isVerified: true,
      ),
      Vendor(
        id: '5',
        name: l10n.vendorName5,
        description: l10n.vendorDesc5,
        location: l10n.locationZarqa,
        rating: 4.4,
        reviewCount: 45,
        phone: '+962 78 567 8901',
        services: [l10n.serviceWallInsulation, l10n.serviceRoofInsulation, l10n.serviceWindowSealing],
        isVerified: false,
      ),
    ];
  }

  // Tag each vendor with a category for filtering (locale-independent)
  static const Map<String, List<String>> _vendorCategories = {
    '1': ['solar'],
    '2': ['solar'],
    '3': ['smart_home'],
    '4': ['hvac'],
    '5': ['insulation'],
  };

  List<Vendor> _filteredVendors(AppLocalizations l10n) {
    final vendors = _buildVendors(l10n);
    if (_selectedFilter == 'all') return vendors;
    return vendors.where((v) {
      final categories = _vendorCategories[v.id] ?? [];
      return categories.contains(_selectedFilter);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.trustedMarketplace),
        backgroundColor: AppTheme.backgroundDark,
      ),
      body: Column(
        children: [
          // Filter chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filterKeys.map((filterKey) {
                  final isSelected = _selectedFilter == filterKey;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(_filterLabel(filterKey, l10n)),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() => _selectedFilter = filterKey);
                      },
                      backgroundColor: AppTheme.backgroundSurface,
                      selectedColor: AppTheme.primaryGreen,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppTheme.textSecondary,
                      ),
                      side: BorderSide(
                        color: isSelected 
                            ? AppTheme.primaryGreen 
                            : Colors.white.withOpacity(0.1),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          
          // Vendors list
          Expanded(
            child: Builder(
              builder: (context) {
                final vendors = _filteredVendors(l10n);
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: vendors.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _VendorCard(vendor: vendors[index]),
                    ).animate(delay: Duration(milliseconds: 50 * index))
                      .fadeIn()
                      .slideY(begin: 0.1);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _VendorCard extends StatelessWidget {
  final Vendor vendor;

  const _VendorCard({required this.vendor});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      vendor.name.substring(0, 2).toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              vendor.name,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (vendor.isVerified) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryGreen.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.verified,
                                    size: 12,
                                    color: AppTheme.primaryLight,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    AppLocalizations.of(context)!.verified,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppTheme.primaryLight,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 14,
                                color: AppTheme.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                vendor.location,
                                style: const TextStyle(
                                  color: AppTheme.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star,
                                size: 14,
                                color: AppTheme.accentGold,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${vendor.rating}',
                                style: const TextStyle(
                                  color: AppTheme.accentGold,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                ' (${vendor.reviewCount})',
                                style: const TextStyle(
                                  color: AppTheme.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              vendor.description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          
          // Services
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: vendor.services.map((service) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    service,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          
          // Actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(AppTheme.radiusMedium),
                bottomRight: Radius.circular(AppTheme.radiusMedium),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showContactDialog(context),
                    icon: const Icon(Icons.phone, size: 18),
                    label: Text(AppLocalizations.of(context)!.call),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showQuoteDialog(context),
                    icon: const Icon(Icons.request_quote, size: 18),
                    label: Text(AppLocalizations.of(context)!.getQuote),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showContactDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.backgroundCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(AppLocalizations.of(context)!.contactVendor(vendor.name)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.phone, color: AppTheme.primaryLight),
              title: Text(vendor.phone),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            if (vendor.email != null)
              ListTile(
                leading: const Icon(Icons.email, color: AppTheme.primaryLight),
                title: Text(vendor.email!),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.close),
          ),
        ],
      ),
    );
  }

  void _showQuoteDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.backgroundCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              AppLocalizations.of(context)!.requestQuoteFrom(vendor.name),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.yourName,
                prefixIcon: const Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.phoneNumber,
                prefixIcon: const Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.briefDescription,
                prefixIcon: const Icon(Icons.description),
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppLocalizations.of(context)!.quoteRequestSent),
                    backgroundColor: AppTheme.success,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(AppLocalizations.of(context)!.sendRequest),
            ),
          ],
        ),
      ),
    );
  }
}
