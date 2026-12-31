import 'package:flutter/widgets.dart';

import '../../services/app_log.dart';
import '../../services/performance_settings.dart';

class PerformanceScope extends InheritedNotifier<PerformanceSettings> {
  const PerformanceScope({
    required PerformanceSettings settings,
    required super.child,
    super.key,
  }) : super(notifier: settings);

  static PerformanceSettings of(BuildContext context) {
    AppLog.instance.trace(
      'lib/common/widgets/performance_scope.dart::PerformanceScope.of',
    );
    return context
        .dependOnInheritedWidgetOfExactType<PerformanceScope>()!
        .notifier!;
  }
}
