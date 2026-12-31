import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../services/app_log.dart';
import '../../services/performance_settings.dart';
import 'performance_scope.dart';

mixin DeferredRebuild<T extends StatefulWidget> on State<T> {
  bool _deferRebuild = false;

  @override
  void didChangeDependencies() {
    AppLog.instance.trace(
      'lib/common/widgets/deferred_rebuild.dart::DeferredRebuild.didChangeDependencies',
    );
    super.didChangeDependencies();
    final settings = PerformanceScope.of(context);
    final ticker = TickerMode.valuesOf(context);
    _deferRebuild =
        settings.enabled(PerformanceOption.pauseHiddenUpdates) &&
        (!settings.uiVisible || !ticker.enabled);
  }

  @override
  void setState(VoidCallback fn) {
    AppLog.instance.trace(
      'lib/common/widgets/deferred_rebuild.dart::DeferredRebuild.setState',
    );
    if (mounted && _deferRebuild) {
      fn();
    } else {
      super.setState(fn);
    }
  }
}

class VisibleListenableBuilder extends StatefulWidget {
  const VisibleListenableBuilder({
    required this.listenable,
    required this.builder,
    this.child,
    super.key,
  });

  final Listenable listenable;
  final TransitionBuilder builder;
  final Widget? child;

  @override
  State<VisibleListenableBuilder> createState() {
    AppLog.instance.trace(
      'lib/common/widgets/deferred_rebuild.dart::VisibleListenableBuilder.createState',
    );
    return _VisibleListenableBuilderState();
  }
}

class _VisibleListenableBuilderState extends State<VisibleListenableBuilder>
    with DeferredRebuild<VisibleListenableBuilder> {
  @override
  void initState() {
    AppLog.instance.trace(
      'lib/common/widgets/deferred_rebuild.dart::_VisibleListenableBuilderState.initState',
    );
    super.initState();
    widget.listenable.addListener(_changed);
  }

  @override
  void didUpdateWidget(covariant VisibleListenableBuilder oldWidget) {
    AppLog.instance.trace(
      'lib/common/widgets/deferred_rebuild.dart::_VisibleListenableBuilderState.didUpdateWidget',
    );
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listenable != widget.listenable) {
      oldWidget.listenable.removeListener(_changed);
      widget.listenable.addListener(_changed);
    }
  }

  void _changed() {
    AppLog.instance.trace(
      'lib/common/widgets/deferred_rebuild.dart::_VisibleListenableBuilderState._changed',
    );
    setState(() {
      AppLog.instance.trace(
        'lib/common/widgets/deferred_rebuild.dart::_VisibleListenableBuilderState._changed.closure#1',
      );
    });
  }

  @override
  void dispose() {
    AppLog.instance.trace(
      'lib/common/widgets/deferred_rebuild.dart::_VisibleListenableBuilderState.dispose',
    );
    widget.listenable.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AppLog.instance.trace(
      'lib/common/widgets/deferred_rebuild.dart::_VisibleListenableBuilderState.build',
    );
    return widget.builder(context, widget.child);
  }
}

// These event streams invalidate service-backed UI; their payload is not state.
class VisibleStreamBuilder extends StatefulWidget {
  const VisibleStreamBuilder({
    required this.stream,
    required this.builder,
    this.child,
    super.key,
  });

  final Stream<void> stream;
  final TransitionBuilder builder;
  final Widget? child;

  @override
  State<VisibleStreamBuilder> createState() {
    AppLog.instance.trace(
      'lib/common/widgets/deferred_rebuild.dart::VisibleStreamBuilder.createState',
    );
    return _VisibleStreamBuilderState();
  }
}

class _VisibleStreamBuilderState extends State<VisibleStreamBuilder>
    with DeferredRebuild<VisibleStreamBuilder> {
  StreamSubscription<void>? _subscription;

  @override
  void initState() {
    AppLog.instance.trace(
      'lib/common/widgets/deferred_rebuild.dart::_VisibleStreamBuilderState.initState',
    );
    super.initState();
    _listen();
  }

  void _listen() {
    AppLog.instance.trace(
      'lib/common/widgets/deferred_rebuild.dart::_VisibleStreamBuilderState._listen',
    );
    _subscription = widget.stream.listen(
      (_) {
        AppLog.instance.trace(
          'lib/common/widgets/deferred_rebuild.dart::_VisibleStreamBuilderState._listen.closure#1',
        );
        _changed();
      },
      onError: (Object error, StackTrace stack) {
        AppLog.instance.trace(
          'lib/common/widgets/deferred_rebuild.dart::_VisibleStreamBuilderState._listen.closure#2',
        );
        _changed();
      },
      onDone: _changed,
    );
  }

  @override
  void didUpdateWidget(covariant VisibleStreamBuilder oldWidget) {
    AppLog.instance.trace(
      'lib/common/widgets/deferred_rebuild.dart::_VisibleStreamBuilderState.didUpdateWidget',
    );
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stream != widget.stream) {
      unawaited(_subscription?.cancel());
      _listen();
    }
  }

  void _changed() {
    AppLog.instance.trace(
      'lib/common/widgets/deferred_rebuild.dart::_VisibleStreamBuilderState._changed',
    );
    if (!mounted) return;
    setState(() {
      AppLog.instance.trace(
        'lib/common/widgets/deferred_rebuild.dart::_VisibleStreamBuilderState._changed.closure#1',
      );
    });
  }

  @override
  void dispose() {
    AppLog.instance.trace(
      'lib/common/widgets/deferred_rebuild.dart::_VisibleStreamBuilderState.dispose',
    );
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AppLog.instance.trace(
      'lib/common/widgets/deferred_rebuild.dart::_VisibleStreamBuilderState.build',
    );
    return widget.builder(context, widget.child);
  }
}
