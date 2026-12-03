import 'dart:ui';

class Device {
  Device._();

  factory Device.get() => Device._();

  bool get isTablet {
    final FlutterView? view = PlatformDispatcher.instance.implicitView;
    if (view == null) return false;
    return view.physicalSize.shortestSide / view.devicePixelRatio >= 600;
  }
}
