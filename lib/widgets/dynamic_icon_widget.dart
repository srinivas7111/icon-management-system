import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../services/icon_service.dart';
import '../models/icon_model.dart';

class DynamicIconWidget extends StatelessWidget {
  final String iconName;
  final String? sizeName;
  final double? customSize;
  final String? colorName;
  final Color? customColor;
  final VoidCallback? onTap;
  final bool showTooltip;

  const DynamicIconWidget({
    Key? key,
    required this.iconName,
    this.sizeName,
    this.customSize,
    this.colorName,
    this.customColor,
    this.onTap,
    this.showTooltip = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final iconService = IconService.instance;

    // Check if service is initialized
    if (!iconService.isInitialized) {
      return _buildLoadingIcon();
    }

    final iconData = iconService.getIcon(iconName);

    if (iconData == null) {
      // Show placeholder or error icon
      return _buildErrorIcon();
    }

    final size = customSize ??
        (sizeName != null
            ? iconService.getSize(sizeName!)
            : iconService.getSize(iconService.getDefaultSize()));

    final color = customColor ??
        (colorName != null
            ? Color(iconService.getColor(colorName!))
            : Color(iconService.getColor(iconService.getDefaultColor())));

    final svgString = _buildSvgString(iconData, color);

    final widget = SizedBox(
      width: size,
      height: size,
      child: SvgPicture.string(
        svgString,
        width: size,
        height: size,
        fit: BoxFit.contain,
        placeholderBuilder: (BuildContext context) => Container(
          width: size,
          height: size,
          color: Colors.grey.withOpacity(0.2),
          child: const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
    );

    Widget finalWidget = widget;

    // Add tooltip if enabled
    if (showTooltip) {
      finalWidget = Tooltip(
        message: '${iconData.name} (${iconData.category ?? 'uncategorized'})',
        child: widget,
      );
    }

    // Add gesture detector if onTap is provided
    if (onTap != null) {
      finalWidget = GestureDetector(
        onTap: onTap,
        child: finalWidget,
      );
    }

    return finalWidget;
  }

  String _buildSvgString(IconDataNew iconData, Color color) {
    final colorHex =
        '#${color.value.toRadixString(16).substring(2).toUpperCase()}';

    return '''
<svg viewBox="${iconData.viewBox}" xmlns="http://www.w3.org/2000/svg">
  <path d="${iconData.path}" fill="$colorHex"/>
</svg>
''';
  }

  Widget _buildErrorIcon() {
    final size = customSize ?? 24.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Icon(
        Icons.help_outline,
        color: Colors.red,
        size: size * 0.6,
      ),
    );
  }

  Widget _buildLoadingIcon() {
    final size = customSize ?? 24.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: SizedBox(
          width: size * 0.6,
          height: size * 0.6,
          child: const CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}
