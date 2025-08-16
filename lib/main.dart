import 'package:flutter/material.dart';
import 'package:myapp/services/icon_service.dart';
import 'package:myapp/widgets/dynamic_icon_widget.dart';
import 'package:myapp/widgets/icon_preview_grid.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dynamic Icon Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: IconDemoHomePage(),
    );
  }
}

class IconDemoHomePage extends StatefulWidget {
  const IconDemoHomePage({super.key});

  @override
  _IconDemoHomePageState createState() => _IconDemoHomePageState();
}

class _IconDemoHomePageState extends State<IconDemoHomePage> {
  String _selectedSize = 'medium';
  String _selectedColor = 'primary';
  String? _selectedCategory;
  bool _isInitialized = false;

  final List<String> _sizeOptions = [
    'tiny',
    'small',
    'medium',
    'large',
    'extraLarge'
  ];
  final List<String> _colorOptions = [
    'primary',
    'secondary',
    'accent',
    'success',
    'warning',
    'error',
    'white',
    'black'
  ];

  @override
  void initState() {
    super.initState();
    _initializeIconService();
  }

  Future<void> _initializeIconService() async {
    try {
      await IconService.instance.initialize(useMockData: true);
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      print('Failed to initialize icon service: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load icons: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dynamic Icon System'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _reloadIcons,
          ),
        ],
      ),
      body: _isInitialized ? _buildMainContent() : _buildLoadingScreen(),
      drawer: _buildControlDrawer(),
    );
  }

  Widget _buildLoadingScreen() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(strokeWidth: 3),
          SizedBox(height: 20),
          Text(
            'Initializing Icon System...',
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return Column(
      children: [
        // Header with current settings
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                offset: const Offset(0, 2),
                blurRadius: 4,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Icon Preview',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  Builder(
                    builder: (context) => IconButton(
                      icon: const Icon(Icons.tune),
                      onPressed: () => Scaffold.of(context).openDrawer(),
                      tooltip: 'Open Controls',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                children: [
                  _buildInfoChip('Size', _selectedSize),
                  _buildInfoChip('Color', _selectedColor),
                  if (_selectedCategory != null)
                    _buildInfoChip('Category', _selectedCategory!),
                ],
              ),
              const SizedBox(height: 12),
              // Sample icons demonstration
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildSampleIcon('home'),
                  _buildSampleIcon('user'),
                  _buildSampleIcon('settings'),
                  _buildSampleIcon('search'),
                  _buildSampleIcon('menu'),
                  _buildSampleIcon('close'),
                ],
              ),
            ],
          ),
        ),
        // Icon grid
        Expanded(
          child: IconPreviewGrid(
            sizeName: _selectedSize,
            colorName: _selectedColor,
            selectedCategory: _selectedCategory,
          ),
        ),
      ],
    );
  }

  Widget _buildSampleIcon(String iconName) {
    return Column(
      children: [
        DynamicIconWidget(
          iconName: iconName,
          sizeName: _selectedSize,
          colorName: _selectedColor,
          showTooltip: true,
          onTap: () => _showIconUsageDialog(iconName),
        ),
        const SizedBox(height: 4),
        Text(
          iconName,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildInfoChip(String label, String value) {
    return Chip(
      avatar: CircleAvatar(
        backgroundColor: Colors.grey[300],
        child: Text(
          label[0],
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ),
      label: Text('$label: $value'),
      backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
    );
  }

  Widget _buildControlDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.tune,
                  color: Colors.white,
                  size: 32,
                ),
                SizedBox(height: 8),
                Text(
                  'Icon Controls',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                  ),
                ),
                Text(
                  'Customize icon appearance',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          // Size selector
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Size',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _sizeOptions.map((size) {
                    final isSelected = size == _selectedSize;
                    return ChoiceChip(
                      label: Text(size),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedSize = size;
                          });
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const Divider(),
          // Color selector
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Color',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _colorOptions.map((color) {
                    final isSelected = color == _selectedColor;
                    return ChoiceChip(
                      label: Text(color),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedColor = color;
                          });
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const Divider(),
          // Category filter
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Category Filter',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    if (_selectedCategory != null)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedCategory = null;
                          });
                        },
                        child: const Text('Clear'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_isInitialized) ...[
                  ...IconService.instance.getAllCategories().map((category) {
                    final isSelected = category == _selectedCategory;
                    return ListTile(
                      title: Text(category),
                      leading: Radio<String>(
                        value: category,
                        groupValue: _selectedCategory,
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value;
                          });
                        },
                      ),
                      dense: true,
                      onTap: () {
                        setState(() {
                          _selectedCategory = category;
                        });
                      },
                    );
                  }).toList(),
                ],
              ],
            ),
          ),
          const Divider(),
          // Service info
          if (_isInitialized) ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Service Info',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text('Version: ${IconService.instance.getVersion()}'),
                  Text(
                      'Total Icons: ${IconService.instance.getAllIconNames().length}'),
                  Text(
                      'Categories: ${IconService.instance.getAllCategories().length}'),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _reloadIcons,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reload Icons'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showIconUsageDialog(String iconName) {
    final iconService = IconService.instance;
    final iconData = iconService.getIcon(iconName);

    if (iconData == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Icon: $iconName'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DynamicIconWidget(
              iconName: iconName,
              sizeName: 'extraLarge',
              colorName: _selectedColor,
            ),
            const SizedBox(height: 16),
            const Text('Usage Example:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'DynamicIconWidget(\n'
                '  iconName: "$iconName",\n'
                '  sizeName: "$_selectedSize",\n'
                '  colorName: "$_selectedColor",\n'
                ')',
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _reloadIcons() async {
    setState(() {
      _isInitialized = false;
    });

    try {
      await IconService.instance.reload(useMockData: true);
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Icons reloaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to reload icons: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
