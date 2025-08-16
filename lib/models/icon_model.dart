class IconDataNew {
  final String name;
  final String path;
  final String viewBox;
  final Map<String, dynamic>? metadata;

  const IconDataNew({
    required this.name,
    required this.path,
    required this.viewBox,
    this.metadata,
  });

  factory IconDataNew.fromJson(Map<String, dynamic> json) {
    return IconDataNew(
      name: json['name'] as String,
      path: json['path'] as String,
      viewBox: json['viewBox'] as String,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'path': path,
      'viewBox': viewBox,
      if (metadata != null) 'metadata': metadata,
    };
  }

  @override
  String toString() {
    return 'IconDataNew(name: $name, path: $path, viewBox: $viewBox, metadata: $metadata)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is IconDataNew &&
        other.name == name &&
        other.path == path &&
        other.viewBox == viewBox;
  }

  @override
  int get hashCode {
    return name.hashCode ^ path.hashCode ^ viewBox.hashCode;
  }

  // Helper methods for metadata access
  String? get category => metadata?['category'] as String?;
  List<String> get keywords {
    final keywordsList = metadata?['keywords'] as List?;
    return keywordsList?.cast<String>() ?? [];
  }
}

class IconConfiguration {
  final String version;
  final Map<String, double> sizes;
  final Map<String, int> colors;
  final List<IconDataNew> icons;
  final Map<String, dynamic>? settings;

  const IconConfiguration({
    required this.version,
    required this.sizes,
    required this.colors,
    required this.icons,
    this.settings,
  });

  factory IconConfiguration.fromJson(Map<String, dynamic> json) {
    return IconConfiguration(
      version: json['version'] as String,
      sizes: Map<String, double>.from(
        (json['sizes'] as Map<String, dynamic>).map(
          (key, value) => MapEntry(key, (value as num).toDouble()),
        ),
      ),
      colors: Map<String, int>.from(json['colors'] as Map<String, dynamic>),
      icons: (json['icons'] as List)
          .map((iconJson) =>
              IconDataNew.fromJson(iconJson as Map<String, dynamic>))
          .toList(),
      settings: json['settings'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'version': version,
      'sizes': sizes,
      'colors': colors,
      'icons': icons.map((icon) => icon.toJson()).toList(),
      if (settings != null) 'settings': settings,
    };
  }

  @override
  String toString() {
    return 'IconConfiguration(version: $version, icons: ${icons.length}, sizes: ${sizes.keys}, colors: ${colors.keys})';
  }

  // Helper methods
  String get defaultSize => settings?['defaultSize'] as String? ?? 'medium';
  String get defaultColor => settings?['defaultColor'] as String? ?? 'primary';
  bool get enableAnimations => settings?['enableAnimations'] as bool? ?? true;
}
