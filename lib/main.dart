import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:system_date_time_format/system_date_time_format.dart';
import 'package:toastification/toastification.dart';

import 'providers/adb_state.dart';
import 'providers/app_state.dart';
import 'providers/casting_state.dart';
import 'providers/cloud_apps_state.dart';
import 'providers/device_state.dart';
import 'providers/settings_state.dart';
import 'providers/task_state.dart';
import 'services/companion_api.dart';
import 'src/l10n/app_localizations.dart';
import 'utils/theme_utils.dart' as app_theme;
import 'widgets/common/status_bar.dart';
import 'widgets/screens/download_apps_screen.dart';
import 'widgets/screens/home_screen.dart';
import 'widgets/screens/manage_apps_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DeviceState()),
        ChangeNotifierProvider(create: (_) => AdbStateProvider()),
        ChangeNotifierProvider(create: (_) => AppState()),
        ChangeNotifierProvider(create: (_) => CloudAppsState()),
        ChangeNotifierProvider(create: (_) => TaskState()),
        ChangeNotifierProvider(create: (_) => SettingsState()),
        ChangeNotifierProvider(create: (_) => CastingState()),
      ],
      child: const SDTFScope(child: YaasCompanionApp()),
    ),
  );
}

class YaasCompanionApp extends StatefulWidget {
  const YaasCompanionApp({super.key});

  @override
  State<YaasCompanionApp> createState() => _YaasCompanionAppState();
}

class _YaasCompanionAppState extends State<YaasCompanionApp> {
  bool _needsAuth = false;

  @override
  void initState() {
    super.initState();
    CompanionApi.instance.onAuthChanged.listen((_) {
      if (mounted) {
        setState(() {
          _needsAuth = CompanionApi.instance.needsAuth;
        });
      }
    });
    CompanionApi.instance.checkInfo();
  }

  @override
  Widget build(BuildContext context) {
    final seed = app_theme.seedFromKey('deep_purple');
    final lightScheme =
        ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light);
    final darkScheme =
        ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark);

    return ToastificationWrapper(
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        themeMode: ThemeMode.dark,
        theme: app_theme.buildAppTheme(lightScheme),
        darkTheme: app_theme.buildAppTheme(darkScheme),
        home: _needsAuth ? const _PinLoginScreen() : const _TabletShell(),
      ),
    );
  }
}

class _PinLoginScreen extends StatefulWidget {
  const _PinLoginScreen();

  @override
  State<_PinLoginScreen> createState() => _PinLoginScreenState();
}

class _PinLoginScreenState extends State<_PinLoginScreen> {
  final _pinController = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await CompanionApi.instance.pair(_pinController.text);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('YAAS Companion', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  const Text('Введите 6-значный PIN-код из настроек YAAS.'),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _pinController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 6,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: '000000',
                      counterText: '',
                    ),
                    onSubmitted: (_) => _submit(),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!,
                        style: TextStyle(color: theme.colorScheme.error)),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Подключиться'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabletShell extends StatefulWidget {
  const _TabletShell();

  @override
  State<_TabletShell> createState() => _TabletShellState();
}

class _TabletShellState extends State<_TabletShell> {
  int _index = 0;
  Timer? _syncTimer;

  @override
  void initState() {
    super.initState();
    _syncAll();
    _syncTimer = Timer.periodic(const Duration(seconds: 3), (_) => _syncAll());
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    super.dispose();
  }

  Future<void> _syncAll() async {
    if (!mounted || CompanionApi.instance.needsAuth) return;
    try {
      final results = await Future.wait([
        CompanionApi.instance.getJson('/api/v1/status'),
        CompanionApi.instance.getJson('/api/v1/apps/installed'),
        CompanionApi.instance.getJson('/api/v1/apps/cloud'),
        CompanionApi.instance.getJson('/api/v1/tasks'),
      ]);
      if (!mounted) return;
      context.read<AdbStateProvider>().updateFromStatus(results[0]);
      context.read<DeviceState>().updateFromApi(
            results[0],
            (results[1]['apps'] as List?) ?? const [],
          );
      context.read<CloudAppsState>().updateFromApi(results[2]);
      context
          .read<TaskState>()
          .updateFromApi((results[3]['tasks'] as List?) ?? const []);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            backgroundColor: colors.surfaceContainerLow,
            labelType: NavigationRailLabelType.all,
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              NavigationRailDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: Text(l10n.navHome),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.apps_outlined),
                selectedIcon: const Icon(Icons.apps),
                label: Text(l10n.navManage),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.cloud_download_outlined),
                selectedIcon: const Icon(Icons.cloud_download),
                label: Text(l10n.navDownload),
              ),
            ],
          ),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: switch (_index) {
                    0 => const HomeScreen(),
                    1 => const ManageAppsScreen(),
                    _ => const DownloadAppsScreen(),
                  },
                ),
                const StatusBar(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
