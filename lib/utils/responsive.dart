import 'package:flutter/material.dart';

/// Breakpoints para diseño responsive
class Breakpoints {
  // Mobile
  static const double mobile = 600;

  // Tablet
  static const double tablet = 900;

  // Desktop
  static const double desktop = 1200;

  // Large Desktop
  static const double largeDesktop = 1800;
}

/// Extensiones para facilitar el uso de responsive design
extension ResponsiveExtension on BuildContext {
  /// Obtiene el tamaño de la pantalla
  Size get screenSize => MediaQuery.of(this).size;

  /// Obtiene el ancho de la pantalla
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Obtiene la altura de la pantalla
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Obtiene el padding seguro (SafeArea)
  EdgeInsets get safePadding => MediaQuery.of(this).padding;

  /// Verifica si es móvil
  bool get isMobile => screenWidth < Breakpoints.mobile;

  /// Verifica si es tablet
  bool get isTablet =>
      screenWidth >= Breakpoints.mobile && screenWidth < Breakpoints.tablet;

  /// Verifica si es desktop
  bool get isDesktop =>
      screenWidth >= Breakpoints.tablet && screenWidth < Breakpoints.desktop;

  /// Verifica si es desktop grande
  bool get isLargeDesktop => screenWidth >= Breakpoints.desktop;

  /// Verifica si es pantalla pequeña (móvil o tablet pequeña)
  bool get isSmallScreen => screenWidth < Breakpoints.tablet;

  /// Verifica si es pantalla grande (tablet o desktop)
  bool get isLargeScreen => screenWidth >= Breakpoints.tablet;

  /// Obtiene el tipo de dispositivo
  DeviceType get deviceType {
    if (isMobile) return DeviceType.mobile;
    if (isTablet) return DeviceType.tablet;
    if (isDesktop) return DeviceType.desktop;
    return DeviceType.largeDesktop;
  }

  /// Obtiene padding responsive según el tamaño de pantalla
  double getResponsivePadding() {
    if (isMobile) return 16.0;
    if (isTablet) return 24.0;
    if (isDesktop) return 32.0;
    return 48.0;
  }

  /// Obtiene padding horizontal responsive
  double getResponsiveHorizontalPadding() {
    if (isMobile) return 16.0;
    if (isTablet) return 32.0;
    if (isDesktop) return 64.0;
    return 128.0;
  }

  /// Obtiene número de columnas para grid responsive
  int getResponsiveColumns(
      {int? mobile, int? tablet, int? desktop, int? largeDesktop}) {
    if (isMobile) return mobile ?? 1;
    if (isTablet) return tablet ?? 2;
    if (isDesktop) return desktop ?? 3;
    return largeDesktop ?? 4;
  }

  /// Obtiene tamaño de fuente responsive
  double getResponsiveFontSize({
    required double mobile,
    double? tablet,
    double? desktop,
    double? largeDesktop,
  }) {
    if (isMobile) return mobile;
    if (isTablet) return tablet ?? mobile * 1.1;
    if (isDesktop) return desktop ?? mobile * 1.2;
    return largeDesktop ?? mobile * 1.3;
  }

  /// Obtiene ancho máximo para contenido centrado
  double getMaxContentWidth() {
    if (isMobile) return double.infinity;
    if (isTablet) return 768.0;
    if (isDesktop) return 1200.0;
    return 1400.0;
  }
}

/// Tipo de dispositivo
enum DeviceType {
  mobile,
  tablet,
  desktop,
  largeDesktop,
}

/// Widget helper para construir widgets responsive
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, DeviceType deviceType) builder;

  const ResponsiveBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return builder(context, context.deviceType);
  }
}

/// Widget helper para construir widgets según breakpoints
class Responsive extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  final Widget? largeDesktop;

  const Responsive({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
    this.largeDesktop,
  });

  @override
  Widget build(BuildContext context) {
    if (context.isLargeDesktop && largeDesktop != null) {
      return largeDesktop!;
    }
    if (context.isDesktop && desktop != null) {
      return desktop!;
    }
    if (context.isTablet && tablet != null) {
      return tablet!;
    }
    return mobile;
  }
}

/// Widget para centrar contenido con ancho máximo
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double? maxWidth;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.padding,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxWidth: maxWidth ?? context.getMaxContentWidth(),
      ),
      padding: padding ??
          EdgeInsets.symmetric(
            horizontal: context.getResponsiveHorizontalPadding(),
            vertical: context.getResponsivePadding(),
          ),
      child: child,
    );
  }
}

/// Widget para grid responsive
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final int? mobileColumns;
  final int? tabletColumns;
  final int? desktopColumns;
  final int? largeDesktopColumns;
  final double spacing;
  final double runSpacing;
  final double? childAspectRatio;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.mobileColumns,
    this.tabletColumns,
    this.desktopColumns,
    this.largeDesktopColumns,
    this.spacing = 16.0,
    this.runSpacing = 16.0,
    this.childAspectRatio,
  });

  @override
  Widget build(BuildContext context) {
    final columns = context.getResponsiveColumns(
      mobile: mobileColumns,
      tablet: tabletColumns,
      desktop: desktopColumns,
      largeDesktop: largeDesktopColumns,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final aspectRatio = childAspectRatio ?? _getDefaultAspectRatio(context);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            childAspectRatio: aspectRatio,
          ),
          itemCount: children.length,
          itemBuilder: (context, index) => children[index],
        );
      },
    );
  }

  double _getDefaultAspectRatio(BuildContext context) {
    if (context.isMobile) return 0.95;
    if (context.isTablet) return 1.0;
    if (context.isDesktop) return 1.0;
    return 0.95;
  }
}
