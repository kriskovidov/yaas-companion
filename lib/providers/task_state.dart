import 'package:flutter/foundation.dart';
import '../src/bindings/bindings.dart';

class TaskInfo {
  final int taskId;
  final TaskKind kind;
  final String? taskName;
  final TaskStatus status;
  final double totalProgress;
  final int currentStep;
  final int totalSteps;
  final double? stepProgress;
  final String message;
  final DateTime startTime;
  DateTime? endTime;

  TaskInfo({
    required this.taskId,
    required this.kind,
    this.taskName,
    required this.status,
    required this.totalProgress,
    required this.currentStep,
    required this.totalSteps,
    this.stepProgress,
    required this.message,
    required this.startTime,
    this.endTime,
  });

  bool get isFinished =>
      status == TaskStatus.completed ||
      status == TaskStatus.failed ||
      status == TaskStatus.cancelled;
}

class TaskState extends ChangeNotifier {
  final List<TaskInfo> _all = [];

  List<TaskInfo> get activeTasks =>
      _all.where((t) => !t.isFinished).toList();

  List<TaskInfo> get recentTasks =>
      _all.where((t) => t.isFinished).toList();

  int get failedTaskCount =>
      _all.where((t) => t.status == TaskStatus.failed).length;

  void clearRecentTasks() {
    _all.removeWhere((t) => t.isFinished);
    notifyListeners();
  }

  void updateFromApi(List<dynamic> raw) {
    _all
      ..clear()
      ..addAll(raw.whereType<Map<String, dynamic>>().map((t) {
        final st = switch (t['status']?.toString()) {
          'completed' => TaskStatus.completed,
          'failed' => TaskStatus.failed,
          'cancelled' => TaskStatus.cancelled,
          'queued' || 'waiting' => TaskStatus.waiting,
          _ => TaskStatus.running,
        };
        final kind = switch (t['kind']?.toString()) {
          'download' => TaskKind.download,
          'downloadInstall' => TaskKind.downloadInstall,
          'installApk' => TaskKind.installApk,
          'installLocalApp' => TaskKind.installLocalApp,
          'backup' || 'backupApp' => TaskKind.backupApp,
          'restoreBackup' => TaskKind.restoreBackup,
          'uninstall' => TaskKind.uninstall,
          'donateApp' => TaskKind.donateApp,
          _ => TaskKind.downloadInstall,
        };
        return TaskInfo(
          taskId: (t['task_id'] as num?)?.toInt() ?? 0,
          kind: kind,
          taskName: t['name']?.toString(),
          status: st,
          totalProgress:
              ((t['total_progress'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 1.0),
          currentStep: (t['current_step'] as num?)?.toInt() ?? 0,
          totalSteps: (t['total_steps'] as num?)?.toInt() ?? 1,
          stepProgress: (t['step_progress'] as num?)?.toDouble(),
          message: t['message']?.toString() ?? '',
          startTime: DateTime.now(),
          endTime: st == TaskStatus.completed ||
                  st == TaskStatus.failed ||
                  st == TaskStatus.cancelled
              ? DateTime.now()
              : null,
        );
      }));
    notifyListeners();
  }
}
