import 'package:flutter/material.dart';

import 'package:worship_app_v2/utilities/formatting.dart';

/// A composite component that handles prayer sections.
/// Refactored to use local state management.
class PrayerSection extends StatelessWidget {
  /// The title for this prayer section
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

  /// Icon for this prayer type
  final IconData? icon;

  const PrayerSection({
    super.key,
    required this.title,
    required this.labelText,
    required this.hintText,
    this.description,
    this.maxLines = 3,
    this.required = false,
    this.icon,
  });

  /// Named constructor for Invocation
  const PrayerSection.invocation({
    super.key,
  }) : title = 'Invocation',
       labelText = 'Invocation/Opening Prayer',
       hintText = 'Enter the opening prayer or invocation...',
       description = '',
       maxLines = 3,
       required = false,
       icon = Icons.favorite;

  /// Named constructor for Prayer of Confession
  const PrayerSection.confession({
    super.key,
  }) : title = 'Prayer of Confession',
       labelText = 'Prayer of Confession',
       hintText = 'Enter the prayer of confession...',
       description = '',
       maxLines = 3,
       required = false,
       icon = Icons.healing;

  /// Named constructor for Assurance of Pardon
  const PrayerSection.assurance({
    super.key,
  }) : title = 'Assurance of Pardon',
       labelText = 'Assurance of Pardon',
       hintText = 'Enter the assurance of pardon...',
       description = '',
       maxLines = 2,
       required = false,
       icon = Icons.check_circle;

  @override
  Widget build(BuildContext context) {
    final TextEditingController controller = TextEditingController();

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FM.BuildHeading2(title),
          if (description != null && description!.isNotEmpty) ...[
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
            keyboardType: TextInputType.multiline,
            validator: (value) {
              if (required && (value == null || value.isEmpty)) {
                return 'This field is required';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}