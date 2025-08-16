import 'package:flutter/material.dart';
import 'package:myapp/models/icon_model.dart';
import 'package:myapp/services/icon_service.dart';
import 'package:myapp/widgets/dynamic_icon_widget.dart';

class IconPreviewGrid extends StatefulWidget {
  final String sizeName;
  final String colorName;
  final String? selectedCategory;

  const IconPreviewGrid({
    super.key,
    this.sizeName = 'medium',
    this.colorName = 'primary',
    this.selectedCategory,
  });

  @override
  State<IconPreviewGrid> createState() => _IconPreviewGridState();
}

class _IconPreviewGridState extends State<IconPreviewGrid> {
  bool _isInitializing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeService();
  }

  Future<void> _initializeService() async {
    if (IconService.instance.isInitialized) return;

    setState(() {
      _isInitializing = true;
      _error = null;
    });

    try {
      await IconService.instance.initialize(useMockData: true);
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading icons...'),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            SizedBox(height: 16),
            Text(
              'Failed to load icons',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _initializeService,
              child: Text('Retry'),
            ),
          ],
        ),
      );
    }

    final iconService = IconService.instance;

    // Get icons based on category filter
    final List<IconDataNew> icons = widget.selectedCategory != null
        ? iconService.searchIcons(category: widget.selectedCategory)
        : iconService
            .getAllIconNames()
            .map((name) => iconService.getIcon(name))
            .where((icon) => icon != null)
            .cast<IconDataNew>()
            .toList();

    if (icons.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No icons found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (widget.selectedCategory != null) ...[
              SizedBox(height: 8),
              Text(
                'No icons in "${widget.selectedCategory}" category',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      );
    }

    return Column(
      children: [
        // Header with icon count and filters
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(
                '${icons.length} icons',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              if (widget.selectedCategory != null) ...[
                Chip(
                  label: Text(widget.selectedCategory!),
                  onDeleted: () {
                    // This would require a callback to parent to clear filter
                  },
                ),
              ],
            ],
          ),
        ),
        // Grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1,
            ),
            itemCount: icons.length,
            itemBuilder: (context, index) {
              final icon = icons[index];
              final iconName = icon.name; // icons is now List<IconDataNew>

              return InkWell(
                onTap: () {
                  // Show icon details or copy to clipboard
                  _showIconDetails(context, iconName);
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.grey.withOpacity(0.2),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Center(
                          child: DynamicIconWidget(
                            iconName: iconName,
                            sizeName: widget.sizeName,
                            colorName: widget.colorName,
                            showTooltip: true,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Text(
                          iconName,
                          style: Theme.of(context).textTheme.bodySmall,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showIconDetails(BuildContext context, String iconName) {
    final iconService = IconService.instance;
    final iconData = iconService.getIcon(iconName);

    if (iconData == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(iconName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: DynamicIconWidget(
                iconName: iconName,
                sizeName: 'extraLarge',
                colorName: widget.colorName,
              ),
            ),
            const SizedBox(height: 16),
            if (iconData.category != null) ...[
              Text('Category: ${iconData.category}'),
              const SizedBox(height: 8),
            ],
            if (iconData.keywords.isNotEmpty) ...[
              Text('Keywords: ${iconData.keywords.join(', ')}'),
              const SizedBox(height: 8),
            ],
            Text('ViewBox: ${iconData.viewBox}'),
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
}
