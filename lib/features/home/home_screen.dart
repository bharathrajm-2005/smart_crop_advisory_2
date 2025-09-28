import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/app_colors.dart';
import '../../core/services/weather_service.dart';
import '../../core/services/government_schemes_service.dart';
import '../../core/models/weather_model.dart';
import '../../core/models/government_scheme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/language_selector.dart';

class HomeScreen extends StatefulWidget {
  final Function(Locale)? onLanguageChanged;

  const HomeScreen({super.key, this.onLanguageChanged});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

extension _ColorUtils on Color {
  Color darken(double amount) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  WeatherModel? _currentWeather;
  List<GovernmentSchemeModel> _featuredSchemes = [];
  bool _isLoadingWeather = false;
  bool _isLoadingSchemes = false;
  String? _weatherError;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _loadWeatherData();
    _loadFeaturedSchemes();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadWeatherData() async {
    setState(() {
      _isLoadingWeather = true;
      _weatherError = null;
    });

    try {
      final weatherService =
          Provider.of<WeatherService>(context, listen: false);
      final weather = await weatherService.getWeatherByLocation();

      if (mounted) {
        setState(() {
          _currentWeather = weather;
          _isLoadingWeather = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _weatherError = e.toString();
          _isLoadingWeather = false;
        });
      }
    }
  }

  Future<void> _loadFeaturedSchemes() async {
    setState(() {
      _isLoadingSchemes = true;
    });

    try {
      final schemesService =
          Provider.of<GovernmentSchemesService>(context, listen: false);
      final schemes = await schemesService.getFeaturedSchemes();

      if (mounted) {
        setState(() {
          _featuredSchemes = schemes.take(3).toList();
          _isLoadingSchemes = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingSchemes = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      // Wrap the body with Banner widget to remove debug banner
      body: Banner(
        message: '', // Empty message to hide the banner
        location: BannerLocation.topStart,
        color: Colors.transparent, // Make banner transparent
        child: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.backgroundGradient,
          ),
          child: CustomScrollView(
            slivers: [
              _buildAnimatedHeroAppBar(localizations),
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeroWeather(localizations),
                        const SizedBox(height: 28),
                        _buildSectionHeader(
                          title: 'Smart Farming Toolkit',
                          subtitle: 'Make confident decisions with AI guidance',
                          icon: Icons.psychology_alt,
                        ),
                        const SizedBox(height: 18),
                        _buildModernSmartToolsSection(localizations),
                        const SizedBox(height: 32),
                        _buildShowcaseRow(localizations),
                        const SizedBox(height: 32),
                        _buildSectionHeader(
                          title: localizations.featuredSchemes,
                          subtitle: 'Latest updates curated for your farm',
                          icon: Icons.account_balance_wallet_outlined,
                          action: TextButton.icon(
                            onPressed: () => Navigator.pushNamed(context, '/government-schemes'),
                            icon: const Icon(Icons.open_in_new, size: 16),
                            label: const Text('View all schemes'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.secondaryDark,
                              textStyle: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _buildModernSchemesSection(localizations),
                        const SizedBox(height: 32),
                        _buildInspirationBanner(localizations),
                        const SizedBox(height: 60),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedHeroAppBar(AppLocalizations localizations) {
    return SliverAppBar(
      expandedHeight: 150,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.emeraldSunrise,
            ),
          ),
          Positioned(
            right: -40,
            bottom: -20,
            child: AnimatedScale(
              duration: const Duration(milliseconds: 800),
              scale: 1.2,
              curve: Curves.easeInOut,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            ),
          ),
          Positioned(
            left: -20,
            top: 40,
            child: AnimatedOpacity(
              opacity: 0.3,
              duration: const Duration(seconds: 2),
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.18),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                              ),
                            ),
                            child: const Icon(Icons.agriculture, color: Colors.white, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            localizations.appName,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const Spacer(),
                          if (widget.onLanguageChanged != null)
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.white.withOpacity(0.2)),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: LanguageSelector(
                                  onLanguageChanged: widget.onLanguageChanged!,
                                  chipColor: Colors.white.withOpacity(0.12),
                                  textStyle: const TextStyle(color: Colors.white),
                                  iconColor: Colors.white,
                                ),
                              ),
                            ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () => _showProfileMenu(context),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white.withOpacity(0.25), width: 1.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(Icons.person, color: Colors.white, size: 22),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Grow smarter, season after season',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Rest of your widget methods remain exactly the same...
  Widget _buildHeroWeather(AppLocalizations localizations) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              colors: [
                const Color(0xFF5EB0F4),
                const Color(0xFF4E94F2),
                const Color(0xFF8EC9F9),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.08),
                blurRadius: 40,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Colors.white.withOpacity(0.25),
                    ),
                    child: const Icon(Icons.sunny, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localizations.todaysWeather,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withOpacity(0.95),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _currentWeather?.cityName ?? 'Your Farm Location',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.schedule, size: 14, color: Colors.white),
                        SizedBox(width: 6),
                        Text('Next 24h', style: TextStyle(color: Colors.white, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (_isLoadingWeather)
                const Center(child: CircularProgressIndicator(color: Colors.white))
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _currentWeather != null
                                ? '${_currentWeather!.temperature.round()}°C'
                                : '25°C',
                            style: const TextStyle(
                              fontSize: 56,
                              fontWeight: FontWeight.w300,
                              color: Colors.white,
                              height: 0.9,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _currentWeather?.description ?? 'Gentle sunshine with light breeze',
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildWeatherMetric(
                          label: 'Humidity',
                          value: _currentWeather != null
                              ? '${_currentWeather!.humidity.round()}%'
                              : '68%',
                          icon: Icons.water_drop,
                        ),
                        const SizedBox(height: 12),
                        _buildWeatherMetric(
                          label: 'Wind',
                          value: _currentWeather != null
                              ? '${_currentWeather!.windSpeed.toStringAsFixed(1)} km/h'
                              : '3.4 km/h',
                          icon: Icons.air,
                        ),
                        const SizedBox(height: 12),
                        _buildWeatherMetric(
                          label: 'Feels like',
                          value: _currentWeather != null
                              ? '${_currentWeather!.feelsLike.round()}°C'
                              : '27°C',
                          icon: Icons.thermostat,
                        ),
                      ],
                    ),
                  ],
                ),
            ],
          ),
        ),
        Positioned(
          right: -30,
          top: -40,
          child: _buildFloatingBubble(110, const Color(0xFFE1F5FE), opacity: 0.45),
        ),
        Positioned(
          left: -20,
          bottom: -46,
          child: _buildFloatingBubble(120, const Color(0xFFE5F9E9), opacity: 0.42),
        ),
        Positioned(
          right: 20,
          bottom: -36,
          child: _buildFloatingBubble(70, const Color(0xFFFFF3E0), opacity: 0.48),
        ),
      ],
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required IconData icon,
    Widget? action,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.secondaryColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.secondaryDark, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            if (action != null) action,
          ],
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildWeatherMetric({required String label, required String value, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.22),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white.withOpacity(0.9)),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingBubble(double size, Color color, {double opacity = 0.3}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(opacity),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(opacity * 0.6),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
    );
  }

  Widget _buildModernSmartToolsSection(AppLocalizations localizations) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 14.0;
        final columns = constraints.maxWidth >= 720
            ? 3
            : constraints.maxWidth >= 320
                ? 2
                : 1;
        final availableWidth = constraints.maxWidth;
        final cardWidth = columns == 1
            ? availableWidth
            : (availableWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            _buildModernToolCard(
              width: cardWidth,
              icon: Icons.psychology_outlined,
              title: localizations.aiAssistant,
              subtitle: 'Personalized AI insights for your farm goals',
              color: const Color(0xFF43A047),
              onTap: () => Navigator.pushNamed(context, '/crop-ai'),
            ),
            _buildModernToolCard(
              width: cardWidth,
              icon: Icons.bug_report_outlined,
              title: localizations.pestDetection,
              subtitle: 'Detect crop issues early with photo analysis',
              color: const Color(0xFFD84315),
              onTap: () => Navigator.pushNamed(context, '/pest-detection'),
            ),
            _buildModernToolCard(
              width: cardWidth,
              icon: Icons.eco_outlined,
              title: 'Crop Recommendation',
              subtitle: 'Choose varieties suited for soil & weather',
              color: const Color(0xFF2E7D32),
              onTap: () => Navigator.pushNamed(context, '/crop-recommendation'),
            ),
            _buildModernToolCard(
              width: cardWidth,
              icon: Icons.cloud_outlined,
              title: localizations.weather,
              subtitle: 'Track forecasts & plan irrigation confidently',
              color: const Color(0xFF1E88E5),
              onTap: () => Navigator.pushNamed(context, '/weather'),
            ),
            _buildModernToolCard(
              width: cardWidth,
              icon: Icons.water_drop_outlined,
              title: localizations.irrigation,
              subtitle: 'Optimize water cycles with precision tips',
              color: const Color(0xFF0097A7),
              onTap: () => Navigator.pushNamed(context, '/irrigation'),
            ),
            _buildModernToolCard(
              width: cardWidth,
              icon: Icons.terrain_outlined,
              title: localizations.soilHealth,
              subtitle: 'Monitor nutrients & soil vitality easily',
              color: const Color(0xFF6D4C41),
              onTap: () => Navigator.pushNamed(context, '/soil-health'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildModernToolCard({
    required double width,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.16), Colors.white.withOpacity(0.82)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 12),
              ),
            ],
            border: Border.all(
              color: color.withOpacity(0.16),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color.withOpacity(0.28)),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary.withOpacity(0.95),
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    'Open tool',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.arrow_outward_rounded, color: color, size: 16),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShowcaseRow(AppLocalizations localizations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: 'Field essentials',
          subtitle: 'Quickly find tools, nutrients, and protection for your crops',
          icon: Icons.shopping_bag_outlined,
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 168,
          child: ListView(
            padding: const EdgeInsets.only(right: 12),
            scrollDirection: Axis.horizontal,
            children: [
              _buildShowcaseCard(
                label: 'Equipment hub',
                accent: AppColors.primaryLight,
                description: 'Discover implements suited for land size & crop stage.',
                actionLabel: 'View equipment',
                icon: Icons.agriculture,
                onTap: () => Navigator.pushNamed(context, '/equipment'),
              ),
              _buildShowcaseCard(
                label: 'Safeguard crops',
                accent: const Color(0xFFF06292),
                description: 'Explore residue-safe pesticides trusted by experts.',
                actionLabel: 'Browse pesticides',
                icon: Icons.shield_moon_outlined,
                onTap: () => Navigator.pushNamed(context, '/pesticides'),
              ),
              _buildShowcaseCard(
                label: 'Nourish soil',
                accent: const Color(0xFFFFB74D),
                description: 'Balanced fertilizer plans tuned to your soil tests.',
                actionLabel: 'See fertilizers',
                icon: Icons.grass,
                onTap: () => Navigator.pushNamed(context, '/fertizilers'),
              ),
              _buildShowcaseCard(
                label: 'Shield against pests',
                accent: const Color(0xFF64B5F6),
                description: 'Targeted insecticides to stop infestations fast.',
                actionLabel: 'Find insecticides',
                icon: Icons.bug_report,
                onTap: () => Navigator.pushNamed(context, '/insecticides'),
              ),
            ].map((card) => Padding(padding: const EdgeInsets.only(right: 14), child: card)).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildShowcaseCard({
    required String label,
    required Color accent,
    required String description,
    required String actionLabel,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final baseColor = accent.withOpacity(0.12);
    final headlineColor = accent.darken(0.25);
    final actionColor = accent.darken(0.35);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 230,
        height: 150,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: [baseColor, Colors.white.withOpacity(0.9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: accent.withOpacity(0.16)),
          boxShadow: [
            BoxShadow(
              color: accent.withOpacity(0.1),
              blurRadius: 14,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: headlineColor, size: 20),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: headlineColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary.withOpacity(0.9),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  actionLabel,
                  style: TextStyle(
                    color: actionColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.arrow_forward, size: 14, color: actionColor),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernSchemesSection(AppLocalizations localizations) {
    final schemes = [
      _buildModernSchemeCard(
        title: 'PM-KISAN Samman Nidhi',
        description: 'Direct financial support credited every season.',
        gradient: const LinearGradient(
          colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        icon: Icons.account_balance,
      ),
      _buildModernSchemeCard(
        title: 'Krishi Sinchayee Yojana',
        description: 'Subsidies for micro irrigation and water efficiency.',
        gradient: const LinearGradient(
          colors: [Color(0xFF1E88E5), Color(0xFF64B5F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        icon: Icons.water_drop,
      ),
      _buildModernSchemeCard(
        title: 'Farmer Producer Org. Fund',
        description: 'Low-interest loans for collective agri-businesses.',
        gradient: const LinearGradient(
          colors: [Color(0xFFF9A825), Color(0xFFFFD54F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        icon: Icons.store_mall_directory,
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: schemes
            .map((card) => Padding(
                  padding: const EdgeInsets.only(right: 18),
                  child: card,
                ))
            .toList(),
      ),
    );
  }

  Widget _buildModernSchemeCard({
    required String title,
    required String description,
    required LinearGradient gradient,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/government-schemes'),
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: gradient,
          boxShadow: [
            BoxShadow(
              color: gradient.colors.first.withOpacity(0.25),
              blurRadius: 24,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
                const Spacer(),
                const Icon(Icons.arrow_outward_rounded, color: Colors.white70, size: 20),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.85),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.88),
                foregroundColor: gradient.colors.first,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              onPressed: () => Navigator.pushNamed(context, '/government-schemes'),
              child: const Text(
                'Check Eligibility',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInspirationBanner(AppLocalizations localizations) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF33691E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 30,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.lightbulb, color: Colors.amberAccent, size: 24),
              SizedBox(width: 12),
              Text(
                'Seasonal inspiration',
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            '"Healthy soil today, abundant harvest tomorrow."',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Let us help you plan crop rotation, manage risk, and stay resilient through every climate shift.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              _buildInspirationChip('Soil care checklist'),
              _buildInspirationChip('Monsoon irrigation tips'),
              _buildInspirationChip('Seed treatment guide'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInspirationChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome, size: 16, color: Colors.white70),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  void _showProfileMenu(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            const CircleAvatar(
              radius: 32,
              backgroundColor: Color(0xFF4CAF50),
              child: Icon(Icons.person, color: Colors.white, size: 32),
            ),
            const SizedBox(height: 16),
            Text(
              localizations.profile,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              localizations.welcomeMessage,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            const SizedBox(height: 24),
            _buildProfileMenuItem(
                Icons.settings_outlined, localizations.settings, localizations),
            _buildProfileMenuItem(
                Icons.help_outline, 'Help & Support', localizations),
            _buildProfileMenuItem(Icons.info_outline, 'About', localizations),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileMenuItem(
      IconData icon, String title, AppLocalizations localizations) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF4CAF50).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: const Color(0xFF4CAF50)),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => Navigator.pop(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showComingSoonDialog(AppLocalizations localizations) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.rocket_launch_outlined,
                color: Color(0xFF4CAF50), size: 24),
            SizedBox(width: 12),
            Text('Coming Soon!', style: TextStyle(fontSize: 18)),
          ],
        ),
        content: const Text(
          'This amazing feature is under development and will be available in the next update.\n\nStay tuned for exciting farming tools!',
          style: TextStyle(fontSize: 14, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Awesome!',
              style: TextStyle(
                  color: Color(0xFF4CAF50), fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}