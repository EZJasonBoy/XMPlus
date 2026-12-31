import 'dart:async';

import 'package:flutter/material.dart';

import '../common/widgets/adaptive_text.dart';
import '../services/app_log.dart';
import '../services/performance_settings.dart';

class PerformanceSettingsPage extends StatefulWidget {
  const PerformanceSettingsPage({required this.settings, super.key});

  final PerformanceSettings settings;

  @override
  State<PerformanceSettingsPage> createState() {
    AppLog.instance.trace(
      'lib/pages/performance_settings_page.dart::PerformanceSettingsPage.createState',
    );
    return _PerformanceSettingsPageState();
  }
}

class _PerformanceSettingsPageState extends State<PerformanceSettingsPage> {
  bool _busy = false;

  static const _options = [
    (
      option: PerformanceOption.staticCovers,
      title: '静止封面',
      description: '停止播放封面的旋转',
    ),
    (
      option: PerformanceOption.serialTasks,
      title: '减少同时下载',
      description: '同时只处理一个下载任务',
    ),
    (
      option: PerformanceOption.reducedRefresh,
      title: '降低进度刷新',
      description: '降低播放、下载进度和文稿的刷新频率',
    ),
    (
      option: PerformanceOption.reducedMotion,
      title: '减少动画',
      description: '减少页面切换和点击动效',
    ),
    (
      option: PerformanceOption.localPlayerUpdates,
      title: '优化播放器刷新',
      description: '减少播放界面的重复刷新',
    ),
    (
      option: PerformanceOption.pauseHiddenUpdates,
      title: '暂停隐藏界面刷新',
      description: '界面隐藏时暂停刷新，播放与下载继续',
    ),
    (
      option: PerformanceOption.resizedImages,
      title: '按显示尺寸加载图片',
      description: '减少封面图片的内存占用',
    ),
  ];

  bool get _hasManual {
    AppLog.instance.trace(
      'lib/pages/performance_settings_page.dart::_PerformanceSettingsPageState._hasManual.get',
    );
    for (final option in PerformanceOption.values) {
      if (widget.settings.isManual(option)) return true;
    }
    return false;
  }

  Future<void> _save(Future<void> Function() update) {
    AppLog.instance.trace(
      'lib/pages/performance_settings_page.dart::_PerformanceSettingsPageState._save',
    );
    return AppLog.instance.runWithErrorScope(() async {
      AppLog.instance.trace(
        'lib/pages/performance_settings_page.dart::_PerformanceSettingsPageState._save.closure#1',
      );
      if (_busy) return;
      setState(() {
        AppLog.instance.trace(
          'lib/pages/performance_settings_page.dart::_PerformanceSettingsPageState._save.closure#1.closure#1',
        );
        _busy = true;
      });
      try {
        await update();
      } catch (error, stack) {
        if (!AppLog.instance.errorWasRecorded(error)) {
          AppLog.instance.write(
            AppLogLevel.error,
            'settings',
            'Saving performance preference failed',
            error: error,
            stackTrace: stack,
          );
        }
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('保存失败，原设置已保留')));
        }
      } finally {
        if (mounted) {
          setState(() {
            AppLog.instance.trace(
              'lib/pages/performance_settings_page.dart::_PerformanceSettingsPageState._save.closure#1.closure#2',
            );
            _busy = false;
          });
        }
      }
    });
  }

  Future<void> _setOption(PerformanceOption option, bool value) {
    AppLog.instance.trace(
      'lib/pages/performance_settings_page.dart::_PerformanceSettingsPageState._setOption',
    );
    return _save(() {
      AppLog.instance.trace(
        'lib/pages/performance_settings_page.dart::_PerformanceSettingsPageState._setOption.closure#1',
      );
      return widget.settings.setOption(option, value);
    });
  }

  void _resetAutomatic() {
    AppLog.instance.trace(
      'lib/pages/performance_settings_page.dart::_PerformanceSettingsPageState._resetAutomatic',
    );
    unawaited(_save(widget.settings.resetAutomatic));
  }

  @override
  Widget build(BuildContext context) {
    AppLog.instance.trace(
      'lib/pages/performance_settings_page.dart::_PerformanceSettingsPageState.build',
    );
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        AppLog.instance.trace(
          'lib/pages/performance_settings_page.dart::_PerformanceSettingsPageState.build.closure#1',
        );
        final theme = Theme.of(context);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: EdgeInsets.all(
                MediaQuery.sizeOf(context).width < 700 ? 12 : 24,
              ),
              children: [
                AdaptiveText('性能', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  '自动配置会按设备调整；手动切换后仅该项不再自动调整，重启后保留。',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                if (_busy) const LinearProgressIndicator(),
                Card(
                  child: Column(
                    children: [
                      for (final item in _options)
                        SwitchListTile.adaptive(
                          key: ValueKey(item.option),
                          title: Row(
                            children: [
                              Expanded(child: Text(item.title)),
                              const SizedBox(width: 12),
                              Text(
                                widget.settings.isManual(item.option)
                                    ? '手动'
                                    : '自动',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          subtitle: Text(item.description),
                          value: widget.settings.enabled(item.option),
                          onChanged: _busy
                              ? null
                              : (value) {
                                  AppLog.instance.trace(
                                    'lib/pages/performance_settings_page.dart::_PerformanceSettingsPageState.build.closure#1.closure#1',
                                  );
                                  unawaited(_setOption(item.option, value));
                                },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: _busy || !_hasManual ? null : _resetAutomatic,
                    child: const Text('恢复自动配置'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
