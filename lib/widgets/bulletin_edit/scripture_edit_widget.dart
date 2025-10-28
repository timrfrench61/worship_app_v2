import 'package:flutter/material.dart';
import 'package:worship_app_v2/utilities/formatting.dart';

/// A composite component that handles scripture reading sections.
/// Refactored to use local state management.
class ScriptureEditWidget extends StatelessWidget {
  /// The title for this scripture section (e.g., "Scripture Reading 1")
  final String title;

  /// The label text for the input field
  final String labelText;

  /// Hint text for the input field
  final String hintText;

  /// Optional description for the section
  final String? description;

  /// Maximum number of lines for the text field
  final int maxLines;

  /// Whether this field is required
  final bool required;

  const ScriptureEditWidget({
    super.key,
    required this.title,
    required this.labelText,
    required this.hintText,
    this.description,
    this.maxLines = 3,
    this.required = false,
  });

  @override
  Widget build(BuildContext context) {
    final TextEditingController controller = TextEditingController();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormattingUtils.BuildHeading2(title),
        if (description != null) ... [
          const SizedBox(height: 8),
          Text(
            description!,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            labelText: labelText,
            hintText: hintText,
          ),
          maxLines: maxLines,
          validator: (value) {
            if (required && (value == null || value.isEmpty)) {
              return 'This field is required';
            }
            return null;
          },
        ),
      ],
    );
  }
}
