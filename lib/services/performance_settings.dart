import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

import '../storage/app_storage.dart';
import 'app_log.dart';

enum PerformanceOption {
  staticCovers,
  serialTasks,
  reducedRefresh,
  reducedMotion,
  localPlayerUpdates,
  pauseHiddenUpdates,
  resizedImages,
}

class PerformanceSettings extends ChangeNotifier {
  PerformanceSettings(this._storage) {
    AppLog.instance.trace(
      'lib/services/performance_settings.dart::PerformanceSettings.new',
    );
    _lowPerformanceDevice = isLowPerformance(
      memoryMegabytes: 0,
      processors: Platform.numberOfProcessors,
    );
  }

  final AppStorage _storage;
  bool _lowPerformanceDevice = false;
  bool _uiVisible = true;

  Map get _overrides {
    AppLog.instance.trace(
      'lib/services/performance_settings.dart::PerformanceSettings._overrides.get',
    );
    final value = (_storage.state['settings'] as Map)['performance'];
    return value is Map ? value : const {};
  }

  bool enabled(PerformanceOption option) {
    AppLog.instance.trace(
      'lib/services/performance_settings.dart::PerformanceSettings.enabled',
    );
    final override = _overrides[option.name];
    if (override is bool) return override;
    return switch (option) {
      PerformanceOption.staticCovers ||
      PerformanceOption.serialTasks ||
      PerformanceOption.reducedRefresh ||
      PerformanceOption.reducedMotion => _lowPerformanceDevice,
      PerformanceOption.localPlayerUpdates ||
      PerformanceOption.pauseHiddenUpdates ||
      PerformanceOption.resizedImages => true,
    };
  }

  bool isManual(PerformanceOption option) {
    AppLog.instance.trace(
      'lib/services/performance_settings.dart::PerformanceSettings.isManual',
    );
    return _overrides[option.name] is bool;
  }

  bool get lowPerformanceDevice {
    AppLog.instance.trace(
      'lib/services/performance_settings.dart::PerformanceSettings.lowPerformanceDevice.get',
    );
    return _lowPerformanceDevice;
  }

  bool get uiVisible {
    AppLog.instance.trace(
      'lib/services/performance_settings.dart::PerformanceSettings.uiVisible.get',
    );
    return _uiVisible;
  }

  void setUiVisible(bool value) {
    AppLog.instance.trace(
      'lib/services/performance_settings.dart::PerformanceSettings.setUiVisible',
    );
    if (_uiVisible == value) return;
    _uiVisible = value;
    notifyListeners();
  }

  static bool isLowPerformance({
    required int memoryMegabytes,
    required int processors,
    bool lowRam = false,
  }) {
    AppLog.instance.trace(
      'lib/services/performance_settings.dart::PerformanceSettings.isLowPerformance',
    );
    return lowRam ||
        (memoryMegabytes > 0 && memoryMegabytes <= 4096) ||
        processors <= 2;
  }

  Future<void> detectDevice() async {
    AppLog.instance.trace(
      'lib/services/performance_settings.dart::PerformanceSettings.detectDevice',
    );
    var memoryMegabytes = 0;
    var lowRam = false;
    final processors = Platform.numberOfProcessors;
    try {
      final deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final info = await deviceInfo.androidInfo;
        memoryMegabytes = info.physicalRamSize;
        lowRam = info.isLowRamDevice;
      } else if (Platform.isWindows) {
        memoryMegabytes =
            (await deviceInfo.windowsInfo).systemMemoryInMegabytes;
      }
    } catch (error, stack) {
      AppLog.instance.write(
        AppLogLevel.warning,
        'performance',
        'Device memory unavailable; using processor count',
        data: {'processors': processors},
        error: error,
        stackTrace: stack,
      );
    }
    final value = isLowPerformance(
      memoryMegabytes: memoryMegabytes,
      processors: processors,
      lowRam: lowRam,
    );
    if (_lowPerformanceDevice == value) return;
    _lowPerformanceDevice = value;
    notifyListeners();
  }

  Future<void> setOption(PerformanceOption option, bool value) async {
    AppLog.instance.trace(
      'lib/services/performance_settings.dart::PerformanceSettings.setOption',
    );
    await _storage.transaction((state) {
      AppLog.instance.trace(
        'lib/services/performance_settings.dart::PerformanceSettings.setOption.closure#1',
      );
      final settings = state['settings'] as Map;
      if (settings['performance'] is! Map) {
        settings['performance'] = <String, dynamic>{};
      }
      (settings['performance'] as Map)[option.name] = value;
    });
    notifyListeners();
  }

  Future<void> resetAutomatic() async {
    AppLog.instance.trace(
      'lib/services/performance_settings.dart::PerformanceSettings.resetAutomatic',
    );
    await _storage.transaction((state) {
      AppLog.instance.trace(
        'lib/services/performance_settings.dart::PerformanceSettings.resetAutomatic.closure#1',
      );
      (state['settings'] as Map).remove('performance');
    });
    notifyListeners();
  }

  void reload() {
    AppLog.instance.trace(
      'lib/services/performance_settings.dart::PerformanceSettings.reload',
    );
    notifyListeners();
  }
}
