import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class DeviceInfo {
  final bool isMobile;
  final bool isTablet;
  final bool isDesktop;
  final String deviceType;
  final double screenWidth;
  final double screenHeight;
  final bool touchSupport;
  final String platform;

  DeviceInfo({
    required this.isMobile,
    required this.isTablet,
    required this.isDesktop,
    required this.deviceType,
    required this.screenWidth,
    required this.screenHeight,
    required this.touchSupport,
    required this.platform,
  });

  void log() {
    print('=== INFORMACIÓN DEL DISPOSITIVO ===');
    print('Tipo: $deviceType');
    print('Móvil: $isMobile');
    print('Tablet: $isTablet');
    print('Desktop: $isDesktop');
    print('Ancho: $screenWidth');
    print('Alto: $screenHeight');
    print('Soporte táctil: $touchSupport');
    print('Plataforma: $platform');
    print('===================================');
  }
}

class DeviceDetector {
  static DeviceInfo detect() {
    if (kIsWeb) {
      return DeviceInfo(
        isMobile: false,
        isTablet: false,
        isDesktop: true,
        deviceType: 'web',
        screenWidth: 0,
        screenHeight: 0,
        touchSupport: false,
        platform: 'web',
      );
    }

    final isMobile = Platform.isAndroid || Platform.isIOS;
    final isTablet = false; // Se puede detectar mejor con device_info_plus
    final isDesktop = Platform.isWindows || Platform.isLinux || Platform.isMacOS;

    String deviceType = 'unknown';
    if (isMobile) {
      deviceType = 'mobile';
    } else if (isTablet) {
      deviceType = 'tablet';
    } else if (isDesktop) {
      deviceType = 'desktop';
    }

    String platform = 'unknown';
    if (Platform.isAndroid) {
      platform = 'Android';
    } else if (Platform.isIOS) {
      platform = 'iOS';
    } else if (Platform.isWindows) {
      platform = 'Windows';
    } else if (Platform.isLinux) {
      platform = 'Linux';
    } else if (Platform.isMacOS) {
      platform = 'macOS';
    }

    return DeviceInfo(
      isMobile: isMobile,
      isTablet: isTablet,
      isDesktop: isDesktop,
      deviceType: deviceType,
      screenWidth: 0, // Se actualizará con MediaQuery
      screenHeight: 0, // Se actualizará con MediaQuery
      touchSupport: isMobile, // Asumimos que móviles tienen touch
      platform: platform,
    );
  }

  static DeviceInfo detectWithContext(BuildContext context) {
    final baseInfo = detect();
    final size = MediaQuery.of(context).size;

    return DeviceInfo(
      isMobile: baseInfo.isMobile || size.width <= 768,
      isTablet: baseInfo.isTablet || (size.width > 768 && size.width <= 1024),
      isDesktop: baseInfo.isDesktop && size.width > 1024,
      deviceType: size.width <= 768
          ? 'mobile'
          : size.width <= 1024
              ? 'tablet'
              : 'desktop',
      screenWidth: size.width,
      screenHeight: size.height,
      touchSupport: baseInfo.touchSupport,
      platform: baseInfo.platform,
    );
  }
}

