import 'package:flutter/material.dart';

/// Utility class for common text formatting and styling
///
/// Usage:
/// - Call `FormattingUtils.init(context)` once (for example in the app's startup)
/// - Then you can call `FormattingUtils.BuildHeading1("Title")` without passing a context
class FormattingUtils {
  static late TextTheme _textTheme;
  static late Color _primaryColor;
  static bool _initialized = false;

  /// Initialize the global theme values from a BuildContext.
  /// Prefer calling this once at app startup (for example in main or top-level widget).
  static void init(BuildContext context) {
    _textTheme = Theme.of(context).textTheme;
    _primaryColor = Theme.of(context).primaryColor;
    _initialized = true;
  }

  static void _ensureInitialized() {
    if (!_initialized) {
      throw StateError('FormattingUtils not initialized. Call FormattingUtils.init(context) first.');
    }
  }

  /// Get a Heading2 TextStyle (no context required after init)
  static TextStyle? GetHeading2Style() {
    _ensureInitialized();
    return _textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: _primaryColor);
  }

  /// Heading 1 widget
  static Widget BuildHeading1(String text) {
    _ensureInitialized();
    return Text(text, style: _textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: _primaryColor));
  }

  /// Heading 2 widget
  static Text BuildHeading2(String text, {bool italic = false, TextStyle? style}) {
    _ensureInitialized();
    final baseStyle = _textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: _primaryColor);
    final mergedStyle = style != null
        ? baseStyle?.merge(style)
        : baseStyle;
    final finalStyle = italic
        ? mergedStyle?.merge(const TextStyle(fontStyle: FontStyle.italic))
        : mergedStyle;
    return Text(text, style: finalStyle);
  }

  /// Heading 3 widget
  static Widget BuildHeading3(String text) {
    _ensureInitialized();
    return Text(text, style: _textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: _primaryColor));
  }

  // Backwards-compatible helpers if you want to pass context directly without init
  static Widget BuildHeading1WithContext(BuildContext context, String text) =>
      Text(text, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor));
  static Text BuildHeading2WithContext(BuildContext context, String text) =>
      Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor));
  static Widget BuildHeading3WithContext(BuildContext context, String text) =>
      Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor));
}

/// Short two-letter alias for convenience. Use `FM.BuildHeading1('Title')` etc.
class FM {
  static void init(BuildContext context) => FormattingUtils.init(context);
  static Widget BuildHeading1(String text) => FormattingUtils.BuildHeading1(text);
  static Text BuildHeading2(String text, {bool italic = false, TextStyle? style}) => FormattingUtils.BuildHeading2(text, italic: italic, style: style);
  static Widget BuildHeading3(String text) => FormattingUtils.BuildHeading3(text);
  static TextStyle? GetHeading2Style() => FormattingUtils.GetHeading2Style();

  // Context-aware helpers
  static Widget BuildHeading1WithContext(BuildContext context, String text) => FormattingUtils.BuildHeading1WithContext(context, text);
  static Text BuildHeading2WithContext(BuildContext context, String text) => FormattingUtils.BuildHeading2WithContext(context, text);
  static Widget BuildHeading3WithContext(BuildContext context, String text) => FormattingUtils.BuildHeading3WithContext(context, text);
}

/// A reusable expandable text field widget with consistent styling and behavior
class ExpandableTextField extends StatefulWidget {
  final String title;
  final String labelText;
  final String hintText;
  final String tooltipText;
  final TextEditingController controller;
  final int maxLines;
  final bool initiallyExpanded;

  const ExpandableTextField({
    super.key,
    required this.title,
    required this.labelText,
    required this.hintText,
    required this.tooltipText,
    required this.controller,
    this.maxLines = 3,
    this.initiallyExpanded = false,
  });

  @override
  State<ExpandableTextField> createState() => _ExpandableTextFieldState();
}

class _ExpandableTextFieldState extends State<ExpandableTextField> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    // Start expanded if there's content or if explicitly set to initially expanded
    _isExpanded = widget.initiallyExpanded || widget.controller.text.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with expand/collapse button
        Row(
      children: [
        FormattingUtils.BuildHeading2WithContext(context, widget.title),
            const Spacer(),
            if (!_isExpanded)
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () {
                  setState(() {
                    _isExpanded = true;
                  });
                },
                tooltip: widget.tooltipText,
              ),
          ],
        ),

        // Expandable content
        if (_isExpanded) ...[
          const SizedBox(height: 16),
          TextFormField(
            controller: widget.controller,
            maxLines: widget.maxLines,
            decoration: InputDecoration(
              labelText: widget.labelText,
              hintText: widget.hintText,
              border: const OutlineInputBorder(),
              filled: true,
              fillColor: Colors.grey.shade50,
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      setState(() {
                        widget.controller.clear();
                        _isExpanded = false;
                      });
                    },
                    tooltip: 'Clear and collapse',
                  ),
                  IconButton(
                    icon: const Icon(Icons.expand_less),
                    onPressed: () {
                      setState(() {
                        _isExpanded = false;
                      });
                    },
                    tooltip: 'Collapse',
                  ),
                ],
              ),
            ),
            onChanged: (value) {
              // Auto-collapse if content becomes empty
              if (value.isEmpty) {
                setState(() {
                  _isExpanded = false;
                });
              }
            },
          ),
        ],
      ],
    );
  }
}
