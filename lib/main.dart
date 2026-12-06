import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const YaasCompanionApp());
}

class YaasCompanionApp extends StatelessWidget {
  const YaasCompanionApp({super.key});

  @override
  Widget build(BuildContext context) {
    final darkScheme = ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
      brightness: Brightness.dark,
    );
    return MaterialApp(
      title: 'YAAS Companion',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ru'), Locale('en')],
      home: const CompanionShell(),
    );
  }
}

class CompanionShell extends StatefulWidget {
  const CompanionShell({super.key});

  @override
  State<CompanionShell> createState() => _CompanionShellState();
}

class _CompanionShellState extends State<CompanionShell> {
  int _tabIndex = 0;
  String? _token;
  bool _needsPin = false;
  bool _loading = true;
  String? _error;

  Map<String, dynamic> _status = {};
  List<Map<String, dynamic>> _cloudApps = [];
  List<Map<String, dynamic>> _installedApps = [];
  List<Map<String, dynamic>> _tasks = [];

  String _cloudQuery = '';
  String _cloudSort = 'name';
  String _installedQuery = '';
  final _pinController = TextEditingController();
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _initConnection();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_needsPin) {
        _refreshAll(silent: true);
      }
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _pinController.dispose();
    super.dispose();
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null && _token!.isNotEmpty)
          'Authorization': 'Bearer $_token',
      };

  Future<Map<String, dynamic>> _getJson(String path) async {
    final res = await http.get(Uri.parse(path), headers: _headers);
    if (res.statusCode == 401) {
      setState(() => _needsPin = true);
      throw Exception('PIN required');
    }
    final data = jsonDecode(res.body);
    if (res.statusCode >= 400) {
      throw Exception((data is Map ? data['error'] : null) ?? 'HTTP ${res.statusCode}');
    }
    return data is Map<String, dynamic> ? data : {};
  }

  Future<Map<String, dynamic>> _postJson(
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final res = await http.post(
      Uri.parse(path),
      headers: _headers,
      body: jsonEncode(body ?? const {}),
    );
    if (res.statusCode == 401) {
      setState(() => _needsPin = true);
      throw Exception('PIN required');
    }
    final data = jsonDecode(res.body);
    if (res.statusCode >= 400) {
      throw Exception((data is Map ? data['error'] : null) ?? 'HTTP ${res.statusCode}');
    }
    return data is Map<String, dynamic> ? data : {};
  }

  Future<void> _initConnection() async {
    try {
      final info = await _getJson('/api/v1/info');
      final requiresPin = info['requires_pin'] == true;
      if (requiresPin && (_token == null || _token!.isEmpty)) {
        setState(() {
          _needsPin = true;
          _loading = false;
        });
        return;
      }
      await _refreshAll();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _refreshAll({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final results = await Future.wait([
        _getJson('/api/v1/status'),
        _getJson('/api/v1/apps/cloud'),
        _getJson('/api/v1/apps/installed'),
        _getJson('/api/v1/tasks'),
      ]);
      if (!mounted) return;
      setState(() {
        _status = results[0];
        _cloudApps = ((results[1]['apps'] as List?) ?? [])
            .whereType<Map<String, dynamic>>()
            .toList();
        _installedApps = ((results[2]['apps'] as List?) ?? [])
            .whereType<Map<String, dynamic>>()
            .toList();
        _tasks = ((results[3]['tasks'] as List?) ?? [])
            .whereType<Map<String, dynamic>>()
            .toList();
        _needsPin = false;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      if (!silent) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  Future<void> _submitPin() async {
    try {
      final res = await _postJson('/api/v1/pair', {
        'pin': _pinController.text.trim(),
        'client_name': 'Meta Quest Browser',
      });
      _token = res['token']?.toString();
      await _refreshAll();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  String _formatSize(int bytes) {
    if (bytes <= 0) return '—';
    final mb = bytes / (1024 * 1024);
    if (mb >= 1024) return '${(mb / 1024).toStringAsFixed(2)} GB';
    return '${mb.toStringAsFixed(0)} MB';
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (_needsPin) {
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
                    Text(
                      'Введите 6-значный PIN-код из настроек YAAS на телефоне.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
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
                      onSubmitted: (_) => _submitPin(),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _submitPin,
                      child: const Text('Подключиться'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final activeTasks = _tasks.where((t) {
      final st = t['status']?.toString() ?? '';
      return st != 'completed' && st != 'failed' && st != 'cancelled';
    }).length;

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            backgroundColor: colors.surfaceContainerLow,
            labelType: NavigationRailLabelType.all,
            selectedIndex: _tabIndex,
            onDestinationSelected: (i) => setState(() => _tabIndex = i),
            destinations: [
              const NavigationRailDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: Text('Главная'),
              ),
              const NavigationRailDestination(
                icon: Icon(Icons.apps_outlined),
                selectedIcon: Icon(Icons.apps),
                label: Text('Управление'),
              ),
              const NavigationRailDestination(
                icon: Icon(Icons.cloud_download_outlined),
                selectedIcon: Icon(Icons.cloud_download),
                label: Text('Загрузка'),
              ),
              NavigationRailDestination(
                icon: Badge(
                  isLabelVisible: activeTasks > 0,
                  label: Text('$activeTasks'),
                  child: const Icon(Icons.checklist_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: activeTasks > 0,
                  label: Text('$activeTasks'),
                  child: const Icon(Icons.checklist),
                ),
                label: const Text('Задачи'),
              ),
            ],
          ),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _error != null
                          ? Center(child: Text(_error!))
                          : switch (_tabIndex) {
                              0 => _buildHomeTab(context),
                              1 => _buildManageTab(context),
                              2 => _buildDownloadTab(context),
                              _ => _buildTasksTab(context),
                            },
                ),
                _buildStatusBar(context, activeTasks),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBar(BuildContext context, int activeTasks) {
    final colors = Theme.of(context).colorScheme;
    final connected = _status['device_connected'] == true;
    final devName = _status['device_name']?.toString() ?? '';
    final battery = _status['battery_level'] ?? 0;

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(
          top: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.35)),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: connected ? Colors.greenAccent : colors.error,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            connected ? '$devName · $battery%' : 'Шлем не подключён',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const Spacer(),
          InkWell(
            onTap: () => setState(() => _tabIndex = 3),
            child: Text(
              activeTasks > 0
                  ? 'Активных задач: $activeTasks'
                  : 'Нет активных задач',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final connected = _status['device_connected'] == true;
    final devName = _status['device_name']?.toString() ?? 'Не подключено';
    final wireless = _status['is_wireless'] == true;
    final battery = (_status['battery_level'] as num?)?.toInt() ?? 0;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('Главная', style: theme.textTheme.headlineMedium),
              const Spacer(),
              IconButton(
                onPressed: _refreshAll,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(
                width: 360,
                child: Card(
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Устройство', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 12),
                        Text(connected ? devName : 'Шлем не подключён',
                            style: theme.textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          connected
                              ? (wireless ? 'Беспроводное ADB' : 'USB ADB')
                              : 'Подключите шлем на телефоне',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        if (connected) ...[
                          const SizedBox(height: 14),
                          Text('Батарея: $battery%'),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(value: battery / 100),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 360,
                child: Card(
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Обзор', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 12),
                        Text('В каталоге: ${_status['cloud_apps_count'] ?? 0}'),
                        const SizedBox(height: 4),
                        Text('Установлено: ${_installedApps.length}'),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            FilledButton(
                              onPressed: () => setState(() => _tabIndex = 2),
                              child: const Text('Каталог'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton.tonal(
                              onPressed: () => setState(() => _tabIndex = 1),
                              child: const Text('Управление'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildManageTab(BuildContext context) {
    final theme = Theme.of(context);
    final q = _installedQuery.trim().toLowerCase();
    final filtered = _installedApps.where((a) {
      final name = (a['label']?.toString() ?? '').toLowerCase();
      final pkg = (a['package_name']?.toString() ?? '').toLowerCase();
      return q.isEmpty || name.contains(q) || pkg.contains(q);
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Text('Управление', style: theme.textTheme.headlineMedium),
              const Spacer(),
              SizedBox(
                width: 240,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Поиск...',
                    isDense: true,
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _installedQuery = v),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _refreshAll,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final app = filtered[i];
                final label = app['label']?.toString() ?? app['package_name']?.toString() ?? '';
                final pkg = app['package_name']?.toString() ?? '';
                final ver = app['version_name']?.toString() ?? '';
                return Card(
                  child: ListTile(
                    title: Text(label),
                    subtitle: Text('$pkg · $ver'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedButton(
                          onPressed: () async {
                            await _postJson('/api/v1/backups/create', {
                              'package_name': pkg,
                              'display_name': label,
                            });
                            _toast('Бэкап запущен: $label');
                          },
                          child: const Text('Бэкап'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.tonal(
                          onPressed: () async {
                            await _postJson('/api/v1/apps/uninstall', {
                              'package_name': pkg,
                            });
                            _toast('Удаление запущено: $label');
                          },
                          child: const Text('Удалить'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadTab(BuildContext context) {
    final theme = Theme.of(context);
    final connected = _status['device_connected'] == true;
    final installedSet =
        _installedApps.map((e) => e['package_name']?.toString()).toSet();
    final q = _cloudQuery.trim().toLowerCase();
    final filtered = _cloudApps.where((a) {
      final name = (a['app_name']?.toString() ?? '').toLowerCase();
      final pkg = (a['true_package_name']?.toString() ?? '').toLowerCase();
      return q.isEmpty || name.contains(q) || pkg.contains(q);
    }).toList();

    filtered.sort((a, b) {
      if (_cloudSort == 'size') {
        return ((b['size'] as num?) ?? 0).compareTo((a['size'] as num?) ?? 0);
      }
      if (_cloudSort == 'date') {
        return (b['last_updated']?.toString() ?? '')
            .compareTo(a['last_updated']?.toString() ?? '');
      }
      return (a['app_name']?.toString() ?? '')
          .compareTo(b['app_name']?.toString() ?? '');
    });

    final visible = filtered.take(150).toList();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Text('Загрузка', style: theme.textTheme.headlineMedium),
              const Spacer(),
              SizedBox(
                width: 240,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Поиск игр...',
                    isDense: true,
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _cloudQuery = v),
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _cloudSort,
                items: const [
                  DropdownMenuItem(value: 'name', child: Text('По названию')),
                  DropdownMenuItem(value: 'size', child: Text('По размеру')),
                  DropdownMenuItem(value: 'date', child: Text('По дате')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _cloudSort = v);
                },
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () async {
                  await _postJson('/api/v1/apps/cloud/refresh');
                  _toast('Обновление каталога...');
                  await Future.delayed(const Duration(seconds: 2));
                  await _refreshAll();
                },
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: visible.length,
              itemBuilder: (context, i) {
                final app = visible[i];
                final name = app['app_name']?.toString() ?? '';
                final fullName = app['full_name']?.toString() ?? '';
                final pkg = app['true_package_name']?.toString() ?? '';
                final ver = app['version_code'] ?? 0;
                final size = (app['size'] as num?)?.toInt() ?? 0;
                final installed = installedSet.contains(pkg);

                return Card(
                  child: ListTile(
                    title: Row(
                      children: [
                        Flexible(child: Text(name, overflow: TextOverflow.ellipsis)),
                        if (installed) ...[
                          const SizedBox(width: 8),
                          const Chip(label: Text('Установлено')),
                        ],
                      ],
                    ),
                    subtitle: Text('$pkg · v$ver · ${_formatSize(size)}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedButton(
                          onPressed: () async {
                            await _postJson('/api/v1/apps/download', {
                              'full_name': fullName,
                              'true_package_name': pkg,
                            });
                            _toast('Загрузка запущена: $name');
                          },
                          child: const Text('Скачать'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: connected
                              ? () async {
                                  await _postJson('/api/v1/apps/install', {
                                    'full_name': fullName,
                                    'true_package_name': pkg,
                                  });
                                  _toast('Установка запущена: $name');
                                }
                              : null,
                          child: const Text('Установить'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTasksTab(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Задачи', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 12),
          Expanded(
            child: _tasks.isEmpty
                ? const Center(child: Text('Нет активных или недавних задач'))
                : ListView.builder(
                    itemCount: _tasks.length,
                    itemBuilder: (context, i) {
                      final t = _tasks[i];
                      final st = t['status']?.toString() ?? '';
                      final active = st != 'completed' &&
                          st != 'failed' &&
                          st != 'cancelled';
                      final progress =
                          ((t['total_progress'] as num?)?.toDouble() ?? 0.0)
                              .clamp(0.0, 1.0);
                      final pct = (progress * 100).round();
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      t['name']?.toString() ??
                                          t['kind']?.toString() ??
                                          '',
                                      style: theme.textTheme.titleSmall,
                                    ),
                                  ),
                                  if (active)
                                    TextButton(
                                      onPressed: () async {
                                        await _postJson('/api/v1/tasks/cancel', {
                                          'task_id': t['task_id'],
                                        });
                                        _toast('Отмена задачи...');
                                      },
                                      child: const Text('Отменить'),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('${t['message'] ?? st} · $pct%',
                                  style: theme.textTheme.bodySmall),
                              if (active) ...[
                                const SizedBox(height: 8),
                                LinearProgressIndicator(value: progress),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
