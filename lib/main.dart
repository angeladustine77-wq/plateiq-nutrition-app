import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/paywall_screen.dart';
import 'services/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PlateIqApp());
}

class PlateIqApp extends StatefulWidget {
  const PlateIqApp({super.key, this.injectedState});

  final AppState? injectedState;

  @override
  State<PlateIqApp> createState() => _PlateIqAppState();
}

class _PlateIqAppState extends State<PlateIqApp> {
  late final AppState _state;
  bool _showOnboardingPaywall = false;

  @override
  void initState() {
    super.initState();
    _state = widget.injectedState ?? AppState();
    if (!_state.ready) {
      _state.init();
    }
    _state.addListener(_onStateChanged);
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChanged);
    if (widget.injectedState == null) {
      _state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget home;
    if (!_state.ready) {
      home = const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.eco_rounded, size: 42, color: AppColors.primary),
              SizedBox(height: 12),
              Text(
                'PlateIQ',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
      );
    } else if (!_state.onboardingComplete) {
      home = OnboardingScreen(
        initialProfile: _state.profile,
        onFinished: (profile) async {
          await _state.completeOnboarding(profile);
          if (!mounted) return;
          setState(() => _showOnboardingPaywall = true);
        },
      );
    } else if (_showOnboardingPaywall && !_state.isPro) {
      home = PaywallScreen(
        state: _state,
        isFromOnboarding: true,
        onClose: () => setState(() => _showOnboardingPaywall = false),
      );
    } else {
      home = HomeShell(state: _state);
    }

    return MaterialApp(
      title: 'PlateIQ',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: home,
    );
  }
}
