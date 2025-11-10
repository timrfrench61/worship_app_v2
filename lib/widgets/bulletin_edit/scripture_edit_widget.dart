import 'package:flutter/material.dart';
import 'package:worship_app_v2/utilities/formatting.dart';

/// A composite component that handles scripture reading sections.
/// Refactored to use local state management.
class ScriptureEditWidget extends StatelessWidget {
  /// The title for this scripture section (e.g., "Scripture Reading 1")
  final String title;
  final String hintText;
  final String? description;
  final int maxLines;
  final bool required;
  final TextEditingController? controller;

  const ScriptureEditWidget({
    super.key,
    required this.title,
    required this.hintText,
    this.description,
    this.maxLines = 3,
    this.required = false,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
  final TextEditingController effectiveController = controller ?? TextEditingController();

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
          controller: effectiveController,
          decoration: InputDecoration(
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
