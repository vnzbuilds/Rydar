import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/shared/widgets/motion/rydar_sheet_motion.dart';
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';
import 'package:rydar/shared/widgets/rydar_logo_mark.dart';
import 'package:rydar/state/auth_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseLoginSheet extends ConsumerStatefulWidget {
  const SupabaseLoginSheet({super.key});

  static Future<void> show(BuildContext context) {
    return RydarSheetMotion.showDraggableBottomSheet<void>(
      context: context,
      builder: (_) => const SupabaseLoginSheet(),
    );
  }

  @override
  ConsumerState<SupabaseLoginSheet> createState() => _SupabaseLoginSheetState();
}

class _SupabaseLoginSheetState extends ConsumerState<SupabaseLoginSheet>
    with SingleTickerProviderStateMixin {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _name = TextEditingController();
  var _isSignUp = false;
  var _busy = false;
  var _awaitingEmailConfirm = false;
  var _obscurePassword = true;
  var _obscureConfirmPassword = true;
  String? _error;
  String? _info;
  late final AnimationController _modeController;

  static const _modeDuration = Duration(milliseconds: 320);

  @override
  void initState() {
    super.initState();
    _modeController = AnimationController(
      vsync: this,
      duration: _modeDuration,
      value: 0,
    );
  }

  @override
  void dispose() {
    _modeController.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _name.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    final email = _email.text.trim();
    final password = _password.text;
    if (_isSignUp && _name.text.trim().isEmpty) return false;
    if (email.isEmpty || !email.contains('@')) return false;
    if (password.length < 6) return false;
    if (_isSignUp && password != _confirmPassword.text) return false;
    return true;
  }

  void _toggleMode() {
    if (_busy) return;
    setState(() {
      _isSignUp = !_isSignUp;
      _error = null;
      _info = null;
      _awaitingEmailConfirm = false;
    });
    if (_isSignUp) {
      _modeController.forward();
    } else {
      _modeController.reverse();
    }
  }

  Future<void> _resendConfirmation() async {
    final email = _email.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = 'Enter your email above first');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).resendSignupConfirmation(email);
      if (!mounted) return;
      setState(() {
        _info = 'Confirmation email sent — tap the link on this phone to open Rydar.';
      });
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    if (!_canSubmit) {
      setState(() {
        _error = _isSignUp && _name.text.trim().isEmpty
            ? 'Enter your display name'
            : _isSignUp && _password.text != _confirmPassword.text
            ? 'Passwords do not match'
            : 'Enter a valid email and password (6+ characters)';
      });
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      final auth = ref.read(authServiceProvider);
      final wasSignUp = _isSignUp;
      if (_isSignUp) {
        final user = await auth.signUp(
          email: _email.text,
          password: _password.text,
          displayName: _name.text.trim(),
        );
        if (!mounted) return;
        if (user == null) {
          setState(() {
            _awaitingEmailConfirm = true;
            _info =
                'Check your email and tap Confirm — it opens Rydar on this phone (not a website).';
            _isSignUp = false;
          });
          _modeController.reverse();
          return;
        }
      } else {
        await auth.signIn(
          email: _email.text,
          password: _password.text,
        );
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(wasSignUp ? 'Account created' : 'Signed in'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Material(
        color: const Color(0xFF121410),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + bottom),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: StaggeredEntrance(
            stagger: const Duration(milliseconds: 45),
            itemDuration: const Duration(milliseconds: 360),
            offsetY: 12,
            children: [
              const RydarSheetDragHandle(),
              Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.88, end: 1),
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) {
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: const RydarLogoMark(
                    size: 40,
                    borderRadius: 10,
                    showBackground: false,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: _modeDuration,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.08),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  _isSignUp ? 'Create account' : 'Sign in',
                  key: ValueKey(_isSignUp),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              AnimatedSwitcher(
                duration: _modeDuration,
                child: Text(
                  _isSignUp
                      ? 'Save your places and ride history in the cloud.'
                      : 'Cloud login via Supabase — sync saved places across devices.',
                  key: ValueKey('sub-$_isSignUp'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizeTransition(
                sizeFactor: CurvedAnimation(
                  parent: _modeController,
                  curve: Curves.easeOutCubic,
                  reverseCurve: Curves.easeInCubic,
                ),
                axisAlignment: -1,
                child: FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _modeController,
                    curve: Curves.easeOut,
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        decoration: _field('Display name'),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                textInputAction: TextInputAction.next,
                decoration: _field('Email'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _password,
                obscureText: _obscurePassword,
                textInputAction:
                    _isSignUp ? TextInputAction.next : TextInputAction.done,
                decoration: _field(
                  'Password (6+ characters)',
                  obscure: _obscurePassword,
                  onToggleObscure: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
                onSubmitted: (_) => _busy ? null : _submit(),
              ),
              SizeTransition(
                sizeFactor: CurvedAnimation(
                  parent: _modeController,
                  curve: Curves.easeOutCubic,
                  reverseCurve: Curves.easeInCubic,
                ),
                axisAlignment: -1,
                child: FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _modeController,
                    curve: Curves.easeOut,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      TextField(
                        controller: _confirmPassword,
                        obscureText: _obscureConfirmPassword,
                        textInputAction: TextInputAction.done,
                        decoration: _field(
                          'Confirm password',
                          obscure: _obscureConfirmPassword,
                          onToggleObscure: () => setState(
                            () => _obscureConfirmPassword =
                                !_obscureConfirmPassword,
                          ),
                        ),
                        onSubmitted: (_) => _busy ? null : _submit(),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                child: _info != null
                    ? Padding(
                        key: ValueKey('info-$_info'),
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          _info!,
                          style: AppTextStyles.textTheme.labelSmall?.copyWith(
                            color: AppColors.primaryLime,
                            height: 1.35,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(key: ValueKey('info-empty')),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                child: _error != null
                    ? Padding(
                        key: ValueKey('err-$_error'),
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          _error!,
                          style: AppTextStyles.textTheme.labelSmall?.copyWith(
                            color: const Color(0xFFFF6666),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(key: ValueKey('err-empty')),
              ),
              const SizedBox(height: 16),
              AnimatedScale(
                scale: _busy ? 0.98 : 1,
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                child: FilledButton(
                  onPressed: _busy ? null : _submit,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: AppColors.primaryLime,
                    foregroundColor: AppColors.onPrimaryLime,
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: _busy
                        ? const SizedBox(
                            key: ValueKey('busy'),
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _isSignUp ? 'Create account' : 'Sign in',
                            key: ValueKey('label-$_isSignUp'),
                          ),
                  ),
                ),
              ),
              if (_awaitingEmailConfirm) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _busy ? null : _resendConfirmation,
                  child: const Text('Resend confirmation email'),
                ),
              ],
              TextButton(
                onPressed: _busy ? null : _toggleMode,
                child: AnimatedSwitcher(
                  duration: _modeDuration,
                  child: Text(
                    _isSignUp
                        ? 'Already have an account? Sign in'
                        : 'New here? Create an account',
                    key: ValueKey('toggle-$_isSignUp'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _field(
    String hint, {
    bool obscure = false,
    VoidCallback? onToggleObscure,
  }) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.warmCard,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color.fromRGBO(255, 220, 120, 0.1),
        ),
      ),
      suffixIcon: onToggleObscure == null
          ? null
          : IconButton(
              tooltip: obscure ? 'Show password' : 'Hide password',
              onPressed: onToggleObscure,
              icon: Icon(
                obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                size: 20,
                color: AppColors.onSurfaceVariant,
              ),
            ),
    );
  }
}
