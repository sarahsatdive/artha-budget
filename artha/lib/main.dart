import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/local_datasource.dart';
import 'domain/usecases/notification_engine.dart';
import 'presentation/app_shell.dart';
import 'presentation/providers/app_providers.dart';
import 'presentation/screens/onboarding/onboarding_flow.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Local persistence
  await LocalDatasource.init();

  // Seed demo data on first run (safe no-op afterward)
  await LocalDatasource().seedDemoData();

  // Smart notifications
  await SmartNotificationEngine.initialize();

  runApp(const ProviderScope(child: ArthaApp()));
}

class ArthaApp extends ConsumerWidget {
  const ArthaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Artha',
      debugShowCheckedModeBanner: false,
      theme: ArthaTheme.light,
      home: const _RootRouter(),
    );
  }
}

/// Decides whether to show onboarding or the main app shell,
/// based on whether a financial profile already exists.
class _RootRouter extends ConsumerStatefulWidget {
  const _RootRouter();

  @override
  ConsumerState<_RootRouter> createState() => _RootRouterState();
}

class _RootRouterState extends ConsumerState<_RootRouter> {
  bool? _hasProfile;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(profileRepoProvider);
    _hasProfile = repo.hasProfile;
  }

  void _onOnboardingComplete() {
    setState(() => _hasProfile = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_hasProfile == true) {
      return const AppShell();
    }
    return OnboardingFlow(onComplete: _onOnboardingComplete);
  }
}
