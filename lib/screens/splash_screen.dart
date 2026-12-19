import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_route.dart';
import '../widgets/pacemaker_logo.dart';
import 'login_screen.dart';

/// Shown right after a role is picked: the logo grows in, then the title,
/// then the tagline, then it fades into that role's login.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.role});

  final UserRole role;

  // Edit each role's tagline here. The volunteer and coordinator ones come
  // from your design. The super coordinator one is a placeholder until I
  // see that splash screen.
  static const Map<UserRole, String> taglines = {
    UserRole.volunteer: 'Empowering every Volunteer',
    UserRole.coordinator: 'Facilitating made easier',
    UserRole.superCoordinator: 'Empowering every Super coordinator',
  };

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  Animation<double> _interval(double begin, double end,
      [Curve curve = Curves.easeOut]) =>
      CurvedAnimation(
        parent: _controller,
        curve: Interval(begin, end, curve: curve),
      );

  late final Animation<double> _logoFade = _interval(0.0, 0.35);
  late final Animation<double> _logoScale = Tween<double>(begin: 0.7, end: 1.0)
      .animate(_interval(0.0, 0.5, Curves.easeOutBack));
  late final Animation<double> _titleFade = _interval(0.35, 0.65);
  late final Animation<double> _taglineFade = _interval(0.6, 0.95);

  @override
  void initState() {
    super.initState();
    _controller.forward().then((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        fadeRoute(LoginScreen(role: widget.role)),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FadeTransition(
              opacity: _logoFade,
              child: ScaleTransition(
                scale: _logoScale,
                child: const PacemakerLogo(size: 200),
              ),
            ),
            const SizedBox(height: 20),
            FadeTransition(
              opacity: _titleFade,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.4),
                  end: Offset.zero,
                ).animate(_titleFade),
                child: Text('Pacemaker Hub', style: text.titleLarge),
              ),
            ),
            const SizedBox(height: 6),
            FadeTransition(
              opacity: _taglineFade,
              child: Text(
                SplashScreen.taglines[widget.role]!,
                style: text.bodyMedium?.copyWith(color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}