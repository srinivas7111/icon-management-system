import 'dart:developer';
import '../models/icon_model.dart';

class IconService {
  static IconService? _instance;
  static IconService get instance => _instance ??= IconService._();
  IconService._();

  IconConfiguration? _configuration;
  Map<String, IconDataNew> _iconCache = {};
  bool _isInitialized = false;

  // Mock JSON data - you can replace this with your API call later
  Map<String, dynamic> get _mockJsonData => {
        "version": "1.0.0",
        "sizes": {
          "tiny": 12,
          "small": 16,
          "medium": 24,
          "large": 32,
          "extraLarge": 48
        },
        "colors": {
          'primary': 0xFF2196F3,
          'secondary': 0xFF757575,
          'accent': 0xFFFF5722,
          'success': 0xFF4CAF50,
          'warning': 0xFFFF9800,
          'error': 0xFFF44336,
          'white': 0xFFFFFFFF,
          'black': 0xFF000000,
        },
        "settings": {
          "defaultSize": "medium",
          "defaultColor": "primary",
          "enableAnimations": true
        },
        "icons": [
          {
            "name": "home",
            "path": "M10 20v-6h4v6h5v-8h3L12 3 2 12h3v8z",
            "viewBox": "0 0 24 24",
            "metadata": {
              "category": "navigation",
              "keywords": ["house", "main", "dashboard"]
            }
          },
          {
            "name": "user",
            "path":
                "M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z",
            "viewBox": "0 0 24 24",
            "metadata": {
              "category": "user",
              "keywords": ["person", "profile", "account"]
            }
          },
          {
            "name": "settings",
            "path":
                "M19.14,12.94c0.04-0.3,0.06-0.61,0.06-0.94c0-0.32-0.02-0.64-0.07-0.94l2.03-1.58c0.18-0.14,0.23-0.41,0.12-0.61 l-1.92-3.32c-0.12-0.22-0.37-0.29-0.59-0.22l-2.39,0.96c-0.5-0.38-1.03-0.7-1.62-0.94L14.4,2.81c-0.04-0.24-0.24-0.41-0.48-0.41 h-3.84c-0.24,0-0.43,0.17-0.47,0.41L9.25,5.35C8.66,5.59,8.12,5.92,7.63,6.29L5.24,5.33c-0.22-0.08-0.47,0-0.59,0.22L2.74,8.87 C2.62,9.08,2.66,9.34,2.86,9.48l2.03,1.58C4.84,11.36,4.82,11.69,4.82,12s0.02,0.64,0.07,0.94l-2.03,1.58 c-0.18,0.14-0.23,0.41-0.12,0.61l1.92,3.32c0.12,0.22,0.37,0.29,0.59,0.22l2.39-0.96c0.5,0.38,1.03,0.7,1.62,0.94l0.36,2.54 c0.05,0.24,0.24,0.41,0.48,0.41h3.84c0.24,0,0.43-0.17,0.47-0.41l0.36-2.54c0.59-0.24,1.13-0.56,1.62-0.94l2.39,0.96 c0.22,0.08,0.47,0,0.59-0.22l1.92-3.32c0.12-0.22,0.07-0.47-0.12-0.61L19.14,12.94z M12,15.6c-1.98,0-3.6-1.62-3.6-3.6 s1.62-3.6,3.6-3.6s3.6,1.62,3.6,3.6S13.98,15.6,12,15.6z",
            "viewBox": "0 0 24 24",
            "metadata": {
              "category": "system",
              "keywords": ["gear", "config", "preferences"]
            }
          },
          {
            "name": "search",
            "path":
                "M15.5 14h-.79l-.28-.27C15.41 12.59 16 11.11 16 9.5 16 5.91 13.09 3 9.5 3S3 5.91 3 9.5 5.91 16 9.5 16c1.61 0 3.09-.59 4.23-1.57l.27.28v.79l5 4.99L20.49 19l-4.99-5zm-6 0C7.01 14 5 11.99 5 9.5S7.01 5 9.5 5 14 7.01 14 9.5 11.99 14 9.5 14z",
            "viewBox": "0 0 24 24",
            "metadata": {
              "category": "action",
              "keywords": ["find", "magnify", "look"]
            }
          },
          {
            "name": "menu",
            "path": "M3 18h18v-2H3v2zm0-5h18v-2H3v2zm0-7v2h18V6H3z",
            "viewBox": "0 0 24 24",
            "metadata": {
              "category": "navigation",
              "keywords": ["hamburger", "bars", "list"]
            }
          },
          {
            "name": "close",
            "path":
                "M19 6.41L17.59 5 12 10.59 6.41 5 5 6.41 10.59 12 5 17.59 6.41 19 12 13.41 17.59 19 19 17.59 13.41 12z",
            "viewBox": "0 0 24 24",
            "metadata": {
              "category": "navigation",
              "keywords": ["x", "cancel", "exit"]
            }
          }
        ]
      };

  // Initialize with mock data (replace with API call later)
  Future<void> initialize({bool useMockData = true}) async {
    try {
      log('Initializing IconService...');

      Map<String, dynamic> configJson;

      if (useMockData) {
        // Simulate network delay
        await Future.delayed(const Duration(milliseconds: 500));
        configJson = _mockJsonData;
        log('Using mock data for initialization');
      } else {
        // TODO: Replace with actual API call
        // final response = await http.get(Uri.parse('your-api-endpoint'));
        // configJson = json.decode(response.body);
        throw UnimplementedError('API integration not yet implemented');
      }

      _configuration = IconConfiguration.fromJson(configJson);
      log('Configuration loaded: ${_configuration.toString()}');

      // Build icon cache for quick access
      _iconCache = {for (final icon in _configuration!.icons) icon.name: icon};
      _isInitialized = true;

      log('IconService initialized with ${_iconCache.length} icons');
    } catch (e) {
      log('Failed to initialize IconService: $e');
      // Load default fallback configuration
      await _loadFallbackConfiguration();
    }
  }

  // Load fallback configuration if initialization fails
  Future<void> _loadFallbackConfiguration() async {
    log('Loading fallback configuration');

    _configuration = const IconConfiguration(
      version: '1.0.0',
      sizes: {
        'tiny': 12.0,
        'small': 16.0,
        'medium': 24.0,
        'large': 32.0,
        'extraLarge': 48.0,
      },
      colors: {
        'primary': 0xFF2196F3,
        'secondary': 0xFF757575,
        'accent': 0xFFFF5722,
        'success': 0xFF4CAF50,
        'warning': 0xFFFF9800,
        'error': 0xFFF44336,
        'white': 0xFFFFFFFF,
        'black': 0xFF000000,
      },
      icons: [
        IconDataNew(
          name: 'home',
          path: 'M10 20v-6h4v6h5v-8h3L12 3 2 12h3v8z',
          viewBox: '0 0 24 24',
          metadata: {
            'category': 'navigation',
            'keywords': ['house', 'main', 'dashboard']
          },
        ),
      ],
      settings: {
        'defaultSize': 'medium',
        'defaultColor': 'primary',
        'enableAnimations': true,
      },
    );

    _iconCache = {for (final icon in _configuration!.icons) icon.name: icon};
    _isInitialized = true;

    log('Fallback configuration loaded');
  }

  // Reload configuration (useful for hot updates)
  Future<void> reload({bool useMockData = true}) async {
    log('Reloading IconService configuration');
    _isInitialized = false;
    _iconCache.clear();
    await initialize(useMockData: useMockData);
  }

  // Get icon by name
  IconDataNew? getIcon(String iconName) {
    _ensureInitialized();
    return _iconCache[iconName];
  }

  // Get all available icon names
  List<String> getAllIconNames() {
    _ensureInitialized();
    return _iconCache.keys.toList()..sort();
  }

  // Get icon size by name
  double getSize(String sizeName) {
    _ensureInitialized();
    return _configuration!.sizes[sizeName] ??
        _configuration!.sizes['medium'] ??
        24.0;
  }

  // Get color by name
  int getColor(String colorName) {
    _ensureInitialized();
    return _configuration!.colors[colorName] ??
        _configuration!.colors['primary'] ??
        0xFF2196F3;
  }

  // Get all available sizes
  Map<String, double> getAllSizes() {
    _ensureInitialized();
    return Map.from(_configuration!.sizes);
  }

  // Get all available colors
  Map<String, int> getAllColors() {
    _ensureInitialized();
    return Map.from(_configuration!.colors);
  }

  // Check if icon exists
  bool hasIcon(String iconName) {
    _ensureInitialized();
    return _iconCache.containsKey(iconName);
  }

  // Get configuration version
  String getVersion() {
    _ensureInitialized();
    return _configuration!.version;
  }

  // Get custom settings
  Map<String, dynamic> getSettings() {
    _ensureInitialized();
    return Map.from(_configuration!.settings ?? {});
  }

  // Get default size name
  String getDefaultSize() {
    _ensureInitialized();
    return _configuration!.settings?['defaultSize'] ?? 'medium';
  }

  // Get default color name
  String getDefaultColor() {
    _ensureInitialized();
    return _configuration!.settings?['defaultColor'] ?? 'primary';
  }

  // Search icons by category or keywords
  List<IconDataNew> searchIcons({String? category, String? keyword}) {
    _ensureInitialized();

    return _iconCache.values.where((icon) {
      final metadata = icon.metadata;
      if (metadata == null) return false;

      bool matchesCategory = category == null ||
          metadata['category']?.toString().toLowerCase() ==
              category.toLowerCase();

      bool matchesKeyword = keyword == null;
      if (keyword != null && metadata['keywords'] is List) {
        final keywords = metadata['keywords'] as List;
        matchesKeyword = keywords.any(
            (k) => k.toString().toLowerCase().contains(keyword.toLowerCase()));
      }

      return matchesCategory && (keyword == null || matchesKeyword);
    }).toList();
  }

  // Get all categories
  List<String> getAllCategories() {
    _ensureInitialized();
    final categories = <String>{};

    for (final icon in _iconCache.values) {
      final category = icon.metadata?['category'] as String?;
      if (category != null) {
        categories.add(category);
      }
    }

    return categories.toList()..sort();
  }

  void _ensureInitialized() {
    if (!_isInitialized) {
      throw Exception(
          'IconService not initialized. Call IconService.instance.initialize() first.');
    }
  }

  // Get initialization status
  bool get isInitialized => _isInitialized;
}
