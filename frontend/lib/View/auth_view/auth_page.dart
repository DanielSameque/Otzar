import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:otzar/Controller/auth_controller/auth_controller.dart';
import 'package:otzar/Model/auth_model/auth_model.dart';
import 'package:otzar/View/auth_view/auth_componentes/auth_form.dart';
import 'package:otzar/View/auth_view/auth_componentes/auth_stage.dart';
import 'package:otzar/src/theme/app_text_theme.dart';
import 'package:otzar/src/theme/app_theme.dart';

/// Jornada de entrada: a marca aparece no centro e sobe até o formulário.
class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage>
    with TickerProviderStateMixin {
  static const _splash = Duration(milliseconds: 1300);
  static const _fade = Duration(milliseconds: 400);

  late final AnimationController _entrance;
  late final AnimationController _flight;
  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _lettersKey = GlobalKey();
  final GlobalKey _brandSlotKey = GlobalKey();
  Timer? _enterShell;
  Rect? _from;
  Rect? _to;
  var _flightQueued = false;
  var _measureAttempts = 0;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(vsync: this, duration: _splash)..forward();
    _flight = AnimationController(vsync: this, duration: _fade);
  }

  @override
  void dispose() {
    _enterShell?.cancel();
    _entrance.dispose();
    _flight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(authControllerProvider);
    final notifier = ref.read(authControllerProvider.notifier);
    final dark = AppTheme.dark(createTextTheme(context, 'Inter', 'Inter'));

    ref.listen(authControllerProvider, (previous, next) {
      final accepted = next.statusCode == 200 || next.statusCode == 201;
      final wasAccepted =
          previous?.statusCode == 200 || previous?.statusCode == 201;

      if (!accepted) {
        _enterShell?.cancel();
        return;
      }

      if (wasAccepted) {
        return;
      }

      _enterShell?.cancel();
      _enterShell = Timer(const Duration(milliseconds: 500), () {
        if (!mounted) {
          return;
        }

        ref.read(authControllerProvider.notifier).commitSession();
      });
    });

    return Theme(
      data: dark,
      child: Scaffold(
        backgroundColor: dark.colorScheme.surface,
        body: AnimatedBuilder(
          animation: Listenable.merge([_entrance, _flight]),
          builder: (context, _) {
            _queueFlight();
            final reveal = Curves.easeOutCubic.transform(_flight.value);
            final showBrand = _flight.isCompleted;
            final flying = _from != null && _to != null && !showBrand;

            return Stack(
              key: _stackKey,
              fit: StackFit.expand,
              children: [
                if (_entrance.isCompleted)
                  IgnorePointer(
                    ignoring: !showBrand,
                    child: Opacity(
                      opacity: reveal,
                      child: _AuthLayout(
                        form: form,
                        onIntent: notifier.setIntent,
                        onEmail: notifier.setEmail,
                        onPassword: notifier.setPassword,
                        onPasswordUnfocused: notifier.unfocusPassword,
                        onSubmit: notifier.submit,
                        onSocial: notifier.signInWithSocial,
                        brandSlotKey: _brandSlotKey,
                        showBrand: showBrand,
                      ),
                    ),
                  ),
                if (!showBrand && flying)
                  Positioned(
                    left: _from!.left + (_to!.left - _from!.left) * reveal,
                    top: _from!.top + (_to!.top - _from!.top) * reveal,
                    child: AuthBrandMark(key: _lettersKey),
                  )
                else if (!showBrand)
                  Center(child: _appearingMark()),
              ],
            );
          },
        ),
      ),
    );
  }

  void _queueFlight() {
    if (!_entrance.isCompleted || _flightQueued || _flight.isAnimating) {
      return;
    }

    _flightQueued = true;
    _measureAndFly();
  }

  void _measureAndFly() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _flight.isAnimating || _flight.isCompleted) {
        return;
      }

      final from = _rectInStack(_lettersKey);
      final to = _rectInStack(_brandSlotKey);

      if (from == null || to == null) {
        _measureAttempts++;
        if (_measureAttempts < 8) {
          _measureAndFly();
          return;
        }

        _flight.value = 1;
        return;
      }

      setState(() {
        _from = from;
        _to = to;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_flight.isAnimating && !_flight.isCompleted) {
          _flight.forward();
        }
      });
    });
  }

  Rect? _rectInStack(GlobalKey key) {
    final target = key.currentContext?.findRenderObject() as RenderBox?;
    final stack = _stackKey.currentContext?.findRenderObject() as RenderBox?;

    if (target == null ||
        stack == null ||
        !target.hasSize ||
        !target.attached ||
        !stack.hasSize ||
        !stack.attached) {
      return null;
    }

    final topLeft = stack.globalToLocal(target.localToGlobal(Offset.zero));

    return topLeft & target.size;
  }

  Widget _appearingMark() {
    final opacity = Curves.easeOutCubic.transform(_entrance.value);

    return Opacity(
      opacity: opacity,
      child: AuthBrandMark(key: _lettersKey),
    );
  }
}

class _AuthLayout extends StatelessWidget {
  const _AuthLayout({
    required this.form,
    required this.onIntent,
    required this.onEmail,
    required this.onPassword,
    required this.onPasswordUnfocused,
    required this.onSubmit,
    required this.onSocial,
    required this.brandSlotKey,
    required this.showBrand,
  });

  final AuthFormState form;
  final ValueChanged<AuthIntent> onIntent;
  final ValueChanged<String> onEmail;
  final ValueChanged<String> onPassword;
  final VoidCallback onPasswordUnfocused;
  final VoidCallback onSubmit;
  final ValueChanged<AuthSocial> onSocial;
  final GlobalKey brandSlotKey;
  final bool showBrand;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final inset = MediaQuery.viewInsetsOf(context).bottom;
        final minHeight = (constraints.maxHeight - 48 - inset).clamp(
          0.0,
          double.infinity,
        );

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(28, 24, 28, 24 + inset),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Opacity(
                        opacity: showBrand ? 1 : 0,
                        child: AuthBrandMark(key: brandSlotKey),
                      ),
                    ),
                    const SizedBox(height: 40),
                    AuthForm(
                      intent: form.intent,
                      email: form.email,
                      password: form.password,
                      statusCode: form.statusCode,
                      onIntent: onIntent,
                      onEmail: onEmail,
                      onPassword: onPassword,
                      onPasswordUnfocused: onPasswordUnfocused,
                      onSubmit: onSubmit,
                      onSocial: onSocial,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
