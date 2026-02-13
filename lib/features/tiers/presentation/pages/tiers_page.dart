import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:heroicons/heroicons.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/models/tier_model.dart';
import '../../../../features/tiers/providers/tiers_provider.dart';

class TiersPage extends ConsumerStatefulWidget {
  const TiersPage({super.key});

  @override
  ConsumerState<TiersPage> createState() => _TiersPageState();
}

class _TiersPageState extends ConsumerState<TiersPage>
    with TickerProviderStateMixin {
  final currencyFormatter = NumberFormat.currency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: 0,
  );

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController, 
        curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
      ),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
    ));
    
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF0FDF4), // Very light green
              Color(0xFFECFDF5), // Light green
              Colors.white,
            ],
            stops: [0.0, 0.4, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              _buildCustomAppBar(context),
              // Scrollable Content
              Expanded(
                child: AnimatedBuilder(
                  animation: Listenable.merge([_fadeController, _slideController]),
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: _buildContent(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final tiersAsync = ref.watch(tiersNotifierProvider);
    
    return tiersAsync.when(
      loading: () => _buildLoadingState(),
      error: (error, stackTrace) => _buildErrorState(error),
      data: (tiers) => _buildTiersContent(tiers),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryGreen),
          ),
          SizedBox(height: 16),
          Text(
            'Loading investment tiers...',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(16),
              ),
              child: const HeroIcon(
                HeroIcons.exclamationTriangle,
                size: 48,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Failed to Load Tiers',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Unable to fetch investment tiers. Please check your connection and try again.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(tiersNotifierProvider.notifier).refreshTiers();
              },
              icon: const HeroIcon(HeroIcons.arrowPath, size: 20),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTiersContent(List<TierModel> tiers) {
    if (tiers.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(tiersNotifierProvider.notifier).refreshTiers();
      },
      color: AppTheme.primaryGreen,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  // Header Section
                  _buildHeaderSection(context, tiers),
                  const SizedBox(height: 32),
                  // Tiers List
                  ..._buildTiersList(tiers),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const HeroIcon(
                HeroIcons.rectangleStack,
                size: 48,
                color: AppTheme.primaryGreen,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No Investment Tiers Available',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Investment tiers are currently being prepared. Please check back later.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(tiersNotifierProvider.notifier).refreshTiers();
              },
              icon: const HeroIcon(HeroIcons.arrowPath, size: 20),
              label: const Text('Refresh'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomAppBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Row(
            children: [
              // Back Button
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const HeroIcon(
                    HeroIcons.arrowLeft,
                    color: AppTheme.primaryGreen,
                    size: 20,
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    context.go('/home');
                  },
                  tooltip: 'Back to Home',
                ),
              ),
              const SizedBox(width: 16),
              // Title
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Investment Tiers',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'Choose your investment level',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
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

  Widget _buildHeaderSection(BuildContext context, List<TierModel> tiers) {
    // Calculate statistics from the tiers
    final totalSlots = tiers.fold<int>(0, (sum, tier) => sum + tier.totalSlots);
    final availableSlots = tiers.fold<int>(0, (sum, tier) => sum + tier.availableSlots);
    final openTiers = tiers.where((tier) => tier.isOpen).length;
    final upcomingTiers = tiers.where((tier) => tier.isUpcoming).length;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryGreen,
            AppTheme.darkGreen,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryGreen.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Pattern
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -30,
            left: -30,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
          // Content
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const HeroIcon(
                  HeroIcons.rectangleStack,
                  size: 40,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Choose Your Investment Tier',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.normal,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Select the tier that matches your investment goals and pocket\nand start earning consistent returns',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withOpacity(0.9),
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              // Statistics Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatItem(context, '$totalSlots', 'Total Slots'),
                  _buildStatItem(context, '$availableSlots', 'Available'),
                  _buildStatItem(context, '$openTiers', 'Open Now'),
                  _buildStatItem(context, '$upcomingTiers', 'Upcoming'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.white.withOpacity(0.8),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildTiersList(List<TierModel> tiers) {
    return tiers.asMap().entries.map((entry) {
      final index = entry.key;
      final tier = entry.value;
      return AnimatedBuilder(
        animation: _slideController,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(
              0,
              (1 - _slideController.value) * 50 * (index + 1),
            ),
            child: Opacity(
              opacity: _slideController.value,
              child: Container(
                margin: const EdgeInsets.only(bottom: 20),
                child: _buildEnhancedTierCard(context, tier, index),
              ),
            ),
          );
        },
      );
    }).toList();
  }

  Widget _buildEnhancedTierCard(BuildContext context, TierModel tier, int index) {
    final isUpcoming = tier.isUpcoming;
    final isClosed = tier.isClosed;
    final isOpen = tier.isOpen;
    
    // Define tier colors based on index
    final tierColors = [
      [AppTheme.primaryGreen, AppTheme.primaryGreen.withOpacity(1.0)], // Blue gradient
      [AppTheme.primaryGreen, AppTheme.primaryGreen.withOpacity(1.0)], // Purple gradient
      [AppTheme.primaryGreen, AppTheme.primaryGreen.withOpacity(1.0)], // Orange gradient
    ];
    
    final gradientColors = tierColors[index % tierColors.length];
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Tier Header with Gradient
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Stack(
              children: [
                // Background Pattern
                Positioned(
                  top: -10,
                  right: -10,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                ),
                // Content
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tier ${tier.name}',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.normal,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Min: ${currencyFormatter.format(tier.minimumInvestment)}',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                        _buildEnhancedStatusBadge(context, tier),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Slots Progress
                    _buildSlotsProgress(context, tier),
                  ],
                ),
              ],
            ),
          ),
          
          // Tier Details
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _buildEnhancedDetailRow(
                  context,
                  'Max Slots per User',
                  tier.maxSlotsPerUser.toString(),
                  HeroIcons.user,
                ),
                const SizedBox(height: 16),
                _buildEnhancedDetailRow(
                  context,
                  'Slot Sales Period',
                  '${DateFormat('MMM dd').format(tier.slotOpenDate)} - ${DateFormat('MMM dd, yyyy').format(tier.slotCloseDate)}',
                  HeroIcons.calendar,
                ),
                const SizedBox(height: 16),
                _buildEnhancedDetailRow(
                  context,
                  'Investment Period',
                  '${DateFormat('MMM dd').format(tier.investmentStartDate)} - ${DateFormat('MMM dd, yyyy').format(tier.investmentEndDate)}',
                  HeroIcons.clock,
                ),
                
                // Countdown for upcoming tiers
                if (isUpcoming) ...[
                  const SizedBox(height: 20),
                  _buildEnhancedCountdown(context, tier),
                ],
                
                const SizedBox(height: 24),
                
                // Action Button
                _buildEnhancedActionButton(context, tier, gradientColors),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotsProgress(BuildContext context, TierModel tier) {
    final progress = (tier.totalSlots - tier.availableSlots) / tier.totalSlots;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Slots Available',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withOpacity(0.9),
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${tier.availableSlots}/${tier.totalSlots}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white.withOpacity(0.3),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Widget _buildEnhancedStatusBadge(BuildContext context, TierModel tier) {
    Color badgeColor;
    String badgeText;
    IconData badgeIcon;
    
    if (tier.isUpcoming) {
      badgeColor = Colors.orange[600]!;
      badgeText = 'Upcoming';
      badgeIcon = Icons.schedule;
    } else if (tier.isOpen) {
      badgeColor = Colors.green[600]!;
      badgeText = 'Open';
      badgeIcon = Icons.check_circle;
    } else {
      badgeColor = Colors.red[600]!;
      badgeText = 'Closed';
      badgeIcon = Icons.cancel;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            badgeIcon,
            size: 16,
            color: badgeColor,
          ),
          const SizedBox(width: 6),
          Text(
            badgeText,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: badgeColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedDetailRow(
    BuildContext context,
    String label,
    String value,
    HeroIcons icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: HeroIcon(
              icon,
              size: 20,
              color: AppTheme.primaryGreen,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedCountdown(BuildContext context, TierModel tier) {
    return StreamBuilder<DateTime>(
      stream: Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now()),
      builder: (context, snapshot) {
        final now = snapshot.data ?? DateTime.now();
        final timeUntilOpen = tier.slotOpenDate.difference(now);
        
        if (timeUntilOpen.isNegative) {
          return const SizedBox.shrink();
        }
        
        final days = timeUntilOpen.inDays;
        final hours = timeUntilOpen.inHours % 24;
        final minutes = timeUntilOpen.inMinutes % 60;
        final seconds = timeUntilOpen.inSeconds % 60;
        
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.primaryGreen, AppTheme.primaryGreen.withOpacity(1.0),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                'Opens in:',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.normal,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildEnhancedCountdownItem(context, days.toString(), 'Days'),
                  _buildEnhancedCountdownItem(context, hours.toString().padLeft(2, '0'), 'Hours'),
                  _buildEnhancedCountdownItem(context, minutes.toString().padLeft(2, '0'), 'Min'),
                  _buildEnhancedCountdownItem(context, seconds.toString().padLeft(2, '0'), 'Sec'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEnhancedCountdownItem(BuildContext context, String value, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.orange[600],
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildEnhancedActionButton(BuildContext context, TierModel tier, List<Color> gradientColors) {
    final isUpcoming = tier.isUpcoming;
    final isClosed = tier.isClosed;
    final isOpen = tier.isOpen;
    
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: isOpen
            ? LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: gradientColors,
              )
            : null,
        color: !isOpen ? Colors.grey[300] : null,
      ),
      child: ElevatedButton(
        onPressed: isOpen ? () {
          HapticFeedback.lightImpact();
          context.go('/tier-details/${tier.id}');
        } : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HeroIcon(
              isUpcoming 
                  ? HeroIcons.clock
                  : isClosed 
                      ? HeroIcons.lockClosed
                      : HeroIcons.arrowRight,
              size: 20,
              color: isOpen ? Colors.white : Colors.grey[600],
            ),
            const SizedBox(width: 8),
            Text(
              isUpcoming 
                  ? 'Coming Soon' 
                  : isClosed 
                      ? 'Closed' 
                      : 'View Details',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isOpen ? Colors.white : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Legacy methods kept for compatibility
  Widget _buildTierCard(BuildContext context, TierModel tier) {
    return _buildEnhancedTierCard(context, tier, 0);
  }

  Widget _buildStatusBadge(BuildContext context, TierModel tier) {
    return _buildEnhancedStatusBadge(context, tier);
  }

  Widget _buildDetailRow(
    BuildContext context,
    String label,
    String value,
    HeroIcons icon,
  ) {
    return _buildEnhancedDetailRow(context, label, value, icon);
  }

  Widget _buildCountdown(BuildContext context, TierModel tier) {
    return _buildEnhancedCountdown(context, tier);
  }

  Widget _buildCountdownItem(BuildContext context, String value, String label) {
    return _buildEnhancedCountdownItem(context, value, label);
  }
}