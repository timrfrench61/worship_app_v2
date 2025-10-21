import 'package:flutter/material.dart';
import 'package:worship_app_v2/utilities/formatting.dart';

/// A composite component that handles prayer sections.
/// Refactored to use local state management.

class PrayerOfConfessionWidget extends StatelessWidget {
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final bool required;
  final bool readOnly;
  const PrayerOfConfessionWidget({
    super.key,
    this.initialValue,
    this.onChanged,
    this.required = false,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final TextEditingController controller = TextEditingController(text: initialValue ?? '');
    final bool isEmptyReadOnly = readOnly && (initialValue == null || initialValue!.trim().isEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FM.BuildHeading2('PRAYER OF CONFESSION'),
        const SizedBox(height: 8),
        if (!isEmptyReadOnly)
          TextFormField(
            controller: controller,
            decoration: readOnly
                ? const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  )
                : const InputDecoration(
                    labelText: 'Prayer of Confession',
                    hintText: 'Enter the prayer of confession...',
                  ),
            maxLines: 3,
            keyboardType: TextInputType.multiline,
            readOnly: readOnly,
            validator: readOnly
                ? null
                : (value) {
                    if (required && (value == null || value.isEmpty)) {
                      return 'This field is required';
                    }
                    return null;
                  },
            onChanged: readOnly ? null : onChanged,
            style: readOnly
                ? Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).disabledColor)
                : null,
          ),
      ],
    );
  }
}
