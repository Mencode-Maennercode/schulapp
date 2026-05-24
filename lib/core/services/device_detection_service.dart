import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DeviceType {
  mobile,
  desktop,
}

final deviceTypeProvider = Provider<DeviceType>((ref) {
  return DeviceDetectionService.getDeviceType();
});

class DeviceDetectionService {
  static DeviceType getDeviceType() {
    // Get the current context if available, otherwise use default logic
    // This will be called from providers, so we need a different approach
    return _detectDeviceType();
  }

  static DeviceType getDeviceTypeFromContext(BuildContext context) {
    return _detectDeviceTypeFromContext(context);
  }

  static DeviceType _detectDeviceType() {
    // Default fallback logic without context
    // In a real implementation, you might want to use platform detection
    // For now, we'll use a simple width-based approach
    return DeviceType.mobile; // Default to mobile for safety
  }

  static DeviceType _detectDeviceTypeFromContext(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    // Device type classification based on screen width
    if (screenWidth < 800) {
      return DeviceType.mobile; // Phones and small tablets
    } else if (screenWidth < 1200) {
      return DeviceType.mobile; // Large tablets and small desktops
    } else {
      return DeviceType.desktop; // Desktop computers and smartboards
    }
  }

  static bool isMobile(BuildContext context) {
    return getDeviceTypeFromContext(context) == DeviceType.mobile;
  }

  static bool isDesktop(BuildContext context) {
    return getDeviceTypeFromContext(context) == DeviceType.desktop;
  }

  static String getDeviceTypeString(BuildContext context) {
    return getDeviceTypeFromContext(context).name;
  }
}
