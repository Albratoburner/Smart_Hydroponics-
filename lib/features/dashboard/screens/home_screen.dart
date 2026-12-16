import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/shared_preferences_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/app_user.dart';
import '../../../domain/entities/sensor_reading.dart';
import '../../../shared/widgets/app_icon_button.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../authentication/providers/auth_controller.dart';
import '../providers/dashboard_controller.dart';
import '../widgets/active_alerts_card.dart';
import '../widgets/alerts_sheet.dart';
import '../widgets/pump_status_card.dart';
import '../widgets/sensor_card.dart';
import '../widgets/system_health_card.dart';

/// Home dashboard for the offline Smart Hydroponics demo.
///
/// Every value shown here comes from [DemoSensorService] and is clearly
/// labelled as demo data. The layout adapts from small phones to tablets and
/// wide screens, and supports both light and dark themes.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refreshDemoData(WidgetRef ref) async {
    ref.read(dashboardControllerProvider.notifier).refresh();
    // Keep the pull-to-refresh indicator visible long enough to feel deliberate.
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final auth = ref.read(authControllerProvider.notifier);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = dialogContext.colors;

        return Dialog(
          backgroundColor: colors.surface,
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: BorderSide(color: colors.border),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: colors.dangerSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.logout_rounded,
                      size: 23,
                      color: colors.dangerText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Sign out?',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "You'll return to the login screen. This demo session is "
                    'stored only on this device.',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          key: const ValueKey('logout_cancel_button'),
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.textPrimary,
                            minimumSize: const Size.fromHeight(48),
                            side: BorderSide(color: colors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          key: const ValueKey('logout_confirm_button'),
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(true),
                          style: FilledButton.styleFrom(
                            backgroundColor: colors.danger,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: const Text('Sign out'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (confirmed == true) {
      await auth.signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final snapshot = ref.watch(dashboardControllerProvider);
    final user = ref.watch(authControllerProvider).user ?? AppUser.demo;

    final screenWidth = MediaQuery.sizeOf(context).width;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final horizontalPadding = screenWidth >= 720
        ? 32.0
        : (screenWidth >= 400 ? 22.0 : 18.0);
    final showDateChip = screenWidth >= 640;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => _refreshDemoData(ref),
          color: colors.primary,
          backgroundColor: colors.surface,
          displacement: 22,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: EdgeInsets.only(bottom: 28 + bottomInset),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    12,
                    horizontalPadding,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DashboardHeader(
                        user: user,
                        onToggleTheme: () {
                          ref
                              .read(themeControllerProvider.notifier)
                              .toggle(Theme.of(context).brightness);
                        },
                        onSignOut: () => _confirmSignOut(context, ref),
                      ),
                      const SizedBox(height: 24),
                      _Greeting(
                        name: user.name,
                        now: DateTime.now(),
                        showDate: showDateChip,
                      ),
                      const SizedBox(height: 18),
                      SystemHealthCard(snapshot: snapshot),
                      const SizedBox(height: 28),
                      _SectionHeader(
                        title: 'Sensor readings',
                        subtitle:
                            'Last updated ${AppFormatters.timeOfDay(snapshot.updatedAt)}',
                        trailing: AppIconButton(
                          key: const ValueKey('dashboard_refresh_button'),
                          icon: Icons.refresh_rounded,
                          tooltip: 'Refresh demo readings',
                          onTap: () {
                            _refreshDemoData(ref);
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      _SensorGrid(sensors: snapshot.sensors),
                      const SizedBox(height: 28),
                      const _SectionHeader(
                        title: 'System status',
                        subtitle: 'Water pump and active alerts',
                      ),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final pumpCard = PumpStatusCard(pump: snapshot.pump);
                          final alertsCard = ActiveAlertsCard(
                            alerts: snapshot.alerts,
                            onViewDetails: () {
                              showAlertsSheet(context, snapshot.alerts);
                            },
                          );

                          if (constraints.maxWidth >= 720) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: pumpCard),
                                const SizedBox(width: 16),
                                Expanded(child: alertsCard),
                              ],
                            );
                          }

                          return Column(
                            children: [
                              pumpCard,
                              const SizedBox(height: 14),
                              alertsCard,
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      const _DemoNotice(),
                      const SizedBox(height: 18),
                      Center(
                        child: Text(
                          '${AppConstants.appName} · Offline demo build '
                          '${AppConstants.appVersion}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.user,
    required this.onToggleTheme,
    required this.onSignOut,
  });

  final AppUser user;
  final VoidCallback onToggleTheme;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 310;
        final logoSize = compact ? 38.0 : 42.0;
        final buttonSize = compact ? 38.0 : 42.0;
        final avatarSize = compact ? 36.0 : 40.0;
        final gap = compact ? 6.0 : 8.0;

        return Row(
          children: [
            AppLogo(size: logoSize),
            SizedBox(width: compact ? 9 : 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConstants.appName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: compact ? 15 : 16.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.35,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tower 01 · Demo farm',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: gap),
            AppIconButton(
              key: const ValueKey('home_theme_toggle'),
              icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
              size: buttonSize,
              iconSize: compact ? 18 : 20,
              onTap: onToggleTheme,
            ),
            SizedBox(width: gap),
            _ProfileMenu(user: user, size: avatarSize, onSignOut: onSignOut),
          ],
        );
      },
    );
  }
}

class _ProfileMenu extends StatelessWidget {
  const _ProfileMenu({
    required this.user,
    required this.size,
    required this.onSignOut,
  });

  final AppUser user;
  final double size;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PopupMenuButton<String>(
      key: const ValueKey('profile_menu_button'),
      tooltip: 'Account menu',
      offset: const Offset(0, 52),
      constraints: const BoxConstraints(minWidth: 232, maxWidth: 280),
      onSelected: (value) {
        if (value == 'sign_out') onSignOut();
      },
      itemBuilder: (menuContext) {
        return <PopupMenuEntry<String>>[
          PopupMenuItem<String>(
            enabled: false,
            padding: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.primarySoft,
                    ),
                    child: Text(
                      user.initials,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: colors.accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const PopupMenuDivider(height: 1),
          PopupMenuItem<String>(
            key: const ValueKey('sign_out_menu_item'),
            value: 'sign_out',
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Row(
              children: [
                Icon(Icons.logout_rounded, size: 18, color: colors.dangerText),
                const SizedBox(width: 9),
                Text(
                  'Sign out',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: colors.dangerText,
                  ),
                ),
              ],
            ),
          ),
        ];
      },
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF24704E), Color(0xFF123F2C)],
          ),
          border: Border.all(color: colors.surface, width: 2),
          boxShadow: [
            BoxShadow(
              color: colors.shadow,
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          user.initials,
          style: TextStyle(
            fontSize: size * 0.32,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({
    required this.name,
    required this.now,
    required this.showDate,
  });

  final String name;
  final DateTime now;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppFormatters.greetingForHour(now.hour),
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.1,
                  color: colors.tealText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  letterSpacing: -0.7,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                "Here's a quick look at your tower today.",
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (showDate) ...[
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 14,
                  color: colors.tealText,
                ),
                const SizedBox(width: 7),
                Text(
                  AppFormatters.shortDate(now),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 19.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
      ],
    );
  }
}

class _SensorGrid extends StatelessWidget {
  const _SensorGrid({required this.sensors});

  final List<SensorReading> sensors;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 900
            ? 4
            : (width >= 620 ? 3 : (width >= 300 ? 2 : 1));
        const spacing = 12.0;
        final cardWidth = (width - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final sensor in sensors)
              SizedBox(
                width: cardWidth,
                child: SensorCard(reading: sensor),
              ),
          ],
        );
      },
    );
  }
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.tealSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.teal.withValues(alpha: 0.20)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 19, color: colors.tealText),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Demo workspace — all sensor values are simulated. No ESP32, '
              'Firebase or live data is connected in this build.',
              style: TextStyle(
                fontSize: 12.3,
                fontWeight: FontWeight.w500,
                height: 1.5,
                color: colors.tealText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
