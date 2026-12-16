import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/shared_preferences_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/system_ui.dart';
import '../../../core/utils/validators.dart';
import '../../../domain/entities/auth_state.dart';
import '../../../shared/widgets/app_icon_button.dart';
import '../../../shared/widgets/app_logo.dart';
import '../providers/auth_controller.dart';
import '../widgets/demo_access_card.dart';
import '../widgets/login_brand_panel.dart';

/// Local sign-in screen for the offline Smart Hydroponics demo.
///
/// No Firebase project is required. The form validates input, shows a loading
/// state, supports password visibility, and signs in with the demo account.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocusNode = FocusNode();

  bool _obscurePassword = true;
  bool _rememberMe = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _autofillDemo() {
    _emailController.text = AppConstants.demoEmail;
    _passwordController.text = AppConstants.demoPassword;
    _emailController.selection = TextSelection.collapsed(
      offset: _emailController.text.length,
    );
    _passwordController.selection = TextSelection.collapsed(
      offset: _passwordController.text.length,
    );
    ref.read(authControllerProvider.notifier).clearError();
    FocusScope.of(context).unfocus();
  }

  void _handleFieldChange(String _) {
    if (ref.read(authControllerProvider).errorMessage != null) {
      ref.read(authControllerProvider.notifier).clearError();
    }
  }

  void _toggleRememberMe() {
    if (ref.read(authControllerProvider).isBusy) return;
    setState(() => _rememberMe = !_rememberMe);
  }

  Future<void> _submit() async {
    final notifier = ref.read(authControllerProvider.notifier);
    if (ref.read(authControllerProvider).isBusy) return;

    FocusScope.of(context).unfocus();
    notifier.clearError();

    if (!(_formKey.currentState?.validate() ?? false)) return;

    await notifier.signIn(
      email: _emailController.text,
      password: _passwordController.text,
      rememberMe: _rememberMe,
    );
  }

  Future<void> _showForgotPasswordDialog() async {
    final useDemo = await showDialog<bool>(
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
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: colors.tealSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.lock_reset_rounded,
                      size: 26,
                      color: colors.tealText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Forgot password?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Password recovery needs a connected account service, and '
                    'this offline demo has no backend. Use the demo account '
                    'to sign in instead.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      height: 1.55,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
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
                          child: const Text('Close'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(true),
                          style: FilledButton.styleFrom(
                            backgroundColor: colors.primary,
                            foregroundColor: colors.onPrimary,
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
                          child: const Text('Use demo account'),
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

    if (useDemo == true && mounted) {
      _autofillDemo();
    }
  }

  void _toggleTheme() {
    ref
        .read(themeControllerProvider.notifier)
        .toggle(Theme.of(context).brightness);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 920;

    return Scaffold(
      backgroundColor: context.colors.background,
      body: isWide
          ? _buildWideLayout(context, authState)
          : _buildCompactLayout(context, authState),
    );
  }

  Widget _buildWideLayout(BuildContext context, AuthState authState) {
    final colors = context.colors;

    return Stack(
      children: [
        SafeArea(
          bottom: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Expanded(
                flex: 11,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 0, 16),
                  child: LoginBrandPanel(),
                ),
              ),
              Expanded(
                flex: 10,
                child: ColoredBox(
                  color: colors.background,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(40, 56, 40, 40),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 430),
                        child: _FadeSlideIn(
                          child: _buildForm(context, authState, compact: false),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 18, right: 24),
              child: _themeButton(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactLayout(BuildContext context, AuthState authState) {
    final colors = context.colors;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.styleFor(context, lightStatusIcons: true),
      child: ColoredBox(
        color: colors.background,
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            children: [
              _LoginHero(themeButton: _themeButton(context, onDark: true)),
              Padding(
                padding: EdgeInsets.fromLTRB(22, 28, 22, 34 + bottomInset),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: _FadeSlideIn(
                      child: _buildForm(context, authState, compact: true),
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

  Widget _themeButton(BuildContext context, {bool onDark = false}) {
    final isDark = context.isDarkMode;

    return AppIconButton(
      key: const ValueKey('login_theme_toggle'),
      icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
      tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      onTap: _toggleTheme,
      backgroundColor: onDark ? Colors.white.withValues(alpha: 0.10) : null,
      foregroundColor: onDark ? Colors.white : null,
      borderColor: onDark ? Colors.white.withValues(alpha: 0.18) : null,
    );
  }

  Widget _buildForm(
    BuildContext context,
    AuthState authState, {
    required bool compact,
  }) {
    final colors = context.colors;
    final isBusy = authState.isBusy;
    final errorMessage = authState.errorMessage;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Welcome back',
            style: TextStyle(
              fontSize: compact ? 28 : 32,
              fontWeight: FontWeight.w800,
              height: 1.12,
              letterSpacing: -0.9,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sign in to continue to your farm dashboard.',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.5,
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: compact ? 20 : 24),
          DemoAccessCard(onAutofill: _autofillDemo, enabled: !isBusy),
          SizedBox(height: compact ? 20 : 24),
          const _FieldLabel('Email address'),
          const SizedBox(height: 8),
          TextFormField(
            key: const ValueKey('login_email_field'),
            controller: _emailController,
            enabled: !isBusy,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email, AutofillHints.username],
            autocorrect: false,
            enableSuggestions: false,
            onChanged: _handleFieldChange,
            validator: AppValidators.email,
            onFieldSubmitted: (_) => _passwordFocusNode.requestFocus(),
            decoration: const InputDecoration(
              hintText: 'you@example.com',
              prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
            ),
          ),
          const SizedBox(height: 16),
          const _FieldLabel('Password'),
          const SizedBox(height: 8),
          TextFormField(
            key: const ValueKey('login_password_field'),
            controller: _passwordController,
            focusNode: _passwordFocusNode,
            enabled: !isBusy,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            autocorrect: false,
            enableSuggestions: false,
            onChanged: _handleFieldChange,
            validator: AppValidators.password,
            onFieldSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: 'Enter your password',
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
              suffixIcon: IconButton(
                key: const ValueKey('login_password_visibility'),
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                onPressed: isBusy
                    ? null
                    : () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 2,
              children: [
                MergeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        key: const ValueKey('login_remember_checkbox'),
                        value: _rememberMe,
                        onChanged: isBusy
                            ? null
                            : (value) =>
                                  setState(() => _rememberMe = value ?? false),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: isBusy ? null : _toggleRememberMe,
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 6,
                          ),
                          child: Text(
                            'Remember me',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  key: const ValueKey('forgot_password_button'),
                  onPressed: isBusy ? null : _showForgotPasswordDialog,
                  child: const Text('Forgot password?'),
                ),
              ],
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: errorMessage == null
                ? const SizedBox(
                    key: ValueKey('login_error_empty'),
                    width: double.infinity,
                  )
                : Padding(
                    key: const ValueKey('login_error_banner'),
                    padding: const EdgeInsets.only(top: 12),
                    child: _ErrorBanner(message: errorMessage),
                  ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              key: const ValueKey('login_submit_button'),
              onPressed: isBusy ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                disabledBackgroundColor: colors.primary,
                disabledForegroundColor: colors.onPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                textStyle: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.1,
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: isBusy
                    ? Row(
                        key: const ValueKey('signing_in_content'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                colors.onPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text('Signing in...'),
                        ],
                      )
                    : const Row(
                        key: ValueKey('sign_in_content'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Sign in'),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded, size: 19),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 13,
                color: colors.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Offline demo · no server or hardware connected',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        color: context.colors.textPrimary,
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: colors.dangerSoft,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: colors.danger.withValues(alpha: 0.24)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 18,
              color: colors.dangerText,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                  color: colors.dangerText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginHero extends StatelessWidget {
  const _LoginHero({required this.themeButton});

  final Widget themeButton;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(34),
        bottomRight: Radius.circular(34),
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1C5B41), Color(0xFF0F3A2A), Color(0xFF0A2A1E)],
            stops: [0, 0.58, 1],
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: BrandBackdrop()),
            Padding(
              padding: EdgeInsets.fromLTRB(22, topInset + 14, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AppLogo(size: 42),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              AppConstants.appName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'CONTROL ROOM',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.35,
                                color: Colors.white.withValues(alpha: 0.74),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      themeButton,
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        height: 1.16,
                        letterSpacing: -0.7,
                        color: Colors.white,
                      ),
                      children: const [
                        TextSpan(text: 'Grow smarter.\n'),
                        TextSpan(text: 'Harvest '),
                        TextSpan(
                          text: 'better.',
                          style: TextStyle(color: Color(0xFF8FE6C0)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Intelligent solar-powered vertical farming.',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.1,
                      color: Colors.white.withValues(alpha: 0.82),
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

/// A short, subtle fade-and-rise used when the login form first appears.
class _FadeSlideIn extends StatelessWidget {
  const _FadeSlideIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 480),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - value)),
            child: child,
          ),
        );
      },
    );
  }
}
