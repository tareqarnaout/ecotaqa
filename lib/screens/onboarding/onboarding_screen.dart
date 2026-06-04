import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:ecotaqa/config/theme.dart';
import 'package:ecotaqa/l10n/app_localizations.dart';
import 'package:ecotaqa/providers/app_provider.dart';
import 'package:ecotaqa/models/home_profile.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Form controllers
  final _homeNameController = TextEditingController(text: 'My Home');
  String _selectedNeighborhood = 'Amman';
  bool _hasAC = true;
  bool _hasElectricHeater = true;
  bool _hasSolarWaterHeater = false;
  int _residents = 4;

  @override
  void dispose() {
    _pageController.dispose();
    _homeNameController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _completeOnboarding() async {
    final provider = context.read<AppProvider>();
    
    // Save home profile
    final homeProfile = HomeProfile(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _homeNameController.text,
      neighborhood: _selectedNeighborhood,
      hasAC: _hasAC,
      hasElectricHeater: _hasElectricHeater,
      hasSolarWaterHeater: _hasSolarWaterHeater,
      numberOfResidents: _residents,
    );
    await provider.saveHomeProfile(homeProfile);
    
    // Mark onboarding as complete
    await provider.completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.backgroundDark,
              AppTheme.primaryDark,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Progress indicator (3 pages now)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: List.generate(3, (index) {
                    return Expanded(
                      child: Container(
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          color: index <= _currentPage
                              ? AppTheme.primaryLight
                              : Colors.white.withOpacity(0.2),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              
              // Pages
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (page) {
                    setState(() => _currentPage = page);
                  },
                  children: [
                    _buildWelcomePage(),
                    _buildHomeProfilePage(),
                    _buildReadyPage(),
                  ],
                ),
              ),
              
              // Navigation buttons
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    if (_currentPage > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _previousPage,
                          child: Text(AppLocalizations.of(context)!.back),
                        ),
                      ),
                    if (_currentPage > 0) const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: GradientButton(
                        text: _currentPage == 2 ? AppLocalizations.of(context)!.getStarted : AppLocalizations.of(context)!.continueBtn,
                        onPressed: () async {
                          if (_currentPage == 2) {
                            await _completeOnboarding();
                          } else {
                            _nextPage();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomePage() {
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryGreen.withOpacity(0.5),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: const Icon(
              Icons.eco,
              size: 70,
              color: Colors.white,
            ),
          ).animate()
            .scale(duration: 600.ms, curve: Curves.elasticOut)
            .fadeIn(),
          
          const SizedBox(height: 48),
          
          Text(
            l.welcomeTitle,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3),
          
          const SizedBox(height: 16),
          
          Text(
            l.welcomeSubtitle,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 400.ms),
          
          const SizedBox(height: 48),
          
          // Feature highlights
          _buildFeatureRow(Icons.receipt_long, l.featureAddBills),
          const SizedBox(height: 16),
          _buildFeatureRow(Icons.trending_up, l.featureSavingsTips),
          const SizedBox(height: 16),
          _buildFeatureRow(Icons.solar_power, l.featureSolarPlan),
        ].animate(interval: 100.ms).fadeIn().slideX(begin: -0.1),
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String text) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.primaryLight),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ],
    );
  }

  Widget _buildHomeProfilePage() {
    final l = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          
          Text(
            l.tellUsAboutHome,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 12),
          
          Text(
            l.homeProfileSubtitle,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          
          const SizedBox(height: 32),
          
          TextField(
            controller: _homeNameController,
            decoration: InputDecoration(
              labelText: l.homeName,
              prefixIcon: const Icon(Icons.home),
            ),
          ),
          
          const SizedBox(height: 20),
          
          DropdownButtonFormField<String>(
            value: _selectedNeighborhood,
            decoration: InputDecoration(
              labelText: l.location,
              prefixIcon: const Icon(Icons.location_on),
            ),
            items: const [
              DropdownMenuItem(value: 'Amman', child: Text('Amman')),
              DropdownMenuItem(value: 'Abdoun', child: Text('Abdoun')),
              DropdownMenuItem(value: 'Dabouq', child: Text('Dabouq')),
              DropdownMenuItem(value: 'Sweifieh', child: Text('Sweifieh')),
              DropdownMenuItem(value: 'Jubeiha', child: Text('Jubeiha')),
              DropdownMenuItem(value: 'Zarqa', child: Text('Zarqa')),
              DropdownMenuItem(value: 'Irbid', child: Text('Irbid')),
            ],
            onChanged: (value) {
              setState(() => _selectedNeighborhood = value ?? 'Amman');
            },
          ),
          
          const SizedBox(height: 24),
          
          Text(
            l.numberOfResidents,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(6, (index) {
              final count = index + 1;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _residents = count),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: _residents == count
                          ? AppTheme.primaryGreen
                          : AppTheme.backgroundSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _residents == count
                            ? AppTheme.primaryLight
                            : Colors.white.withOpacity(0.1),
                      ),
                    ),
                    child: Text(
                      count == 6 ? '6+' : '$count',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _residents == count 
                            ? Colors.white 
                            : AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          
          const SizedBox(height: 32),
          
          Text(
            l.appliancesLabel,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          
          _buildToggleTile(
            l.airConditioning,
            Icons.ac_unit,
            _hasAC,
            (val) => setState(() => _hasAC = val),
          ),
          _buildToggleTile(
            l.electricHeater,
            Icons.whatshot,
            _hasElectricHeater,
            (val) => setState(() => _hasElectricHeater = val),
          ),
          _buildToggleTile(
            l.solarWaterHeater,
            Icons.solar_power,
            _hasSolarWaterHeater,
            (val) => setState(() => _hasSolarWaterHeater = val),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleTile(
    String title,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryLight),
          const SizedBox(width: 16),
          Expanded(child: Text(title)),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.primaryLight,
          ),
        ],
      ),
    );
  }

  Widget _buildReadyPage() {
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.goldGradient,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accentGold.withOpacity(0.5),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: const Icon(
              Icons.rocket_launch,
              size: 70,
              color: Colors.white,
            ),
          ).animate()
            .scale(duration: 600.ms, curve: Curves.elasticOut),
          
          const SizedBox(height: 48),
          
          Text(
            l.youreAllSet,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 16),
          
          Text(
            l.startGreenJourney,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 48),
          
          // Journey preview
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildJourneyStep('1', l.audit, true),
              _buildJourneyLine(),
              _buildJourneyStep('2', l.optimize, false),
              _buildJourneyLine(),
              _buildJourneyStep('3', l.transition, false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildJourneyStep(String number, String label, bool active) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: active ? AppTheme.primaryGradient : null,
            color: active ? null : AppTheme.backgroundSurface,
            border: Border.all(
              color: active ? AppTheme.primaryLight : Colors.white.withOpacity(0.2),
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              number,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: active ? Colors.white : AppTheme.textMuted,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: active ? AppTheme.primaryLight : AppTheme.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildJourneyLine() {
    return Container(
      width: 40,
      height: 2,
      margin: const EdgeInsets.only(bottom: 24),
      color: Colors.white.withOpacity(0.2),
    );
  }
}
