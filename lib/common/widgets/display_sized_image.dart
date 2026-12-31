import 'package:flutter/widgets.dart';

import '../../services/app_log.dart';
import '../../services/performance_settings.dart';
import 'performance_scope.dart';

ImageProvider displaySizedImage(
  BuildContext context,
  ImageProvider image, {
  required double width,
  required double height,
}) {
  AppLog.instance.trace(
    'lib/common/widgets/display_sized_image.dart::displaySizedImage',
  );
  if (!PerformanceScope.of(context).enabled(PerformanceOption.resizedImages)) {
    return image;
  }
  final ratio = MediaQuery.devicePixelRatioOf(context);
  return ResizeImage(
    image,
    width: (width * ratio).ceil(),
    height: (height * ratio).ceil(),
    policy: ResizeImagePolicy.fit,
    allowUpscaling: false,
  );
}
