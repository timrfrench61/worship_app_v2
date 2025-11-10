import 'package:flutter/material.dart';
import 'package:worship_app_v2/utilities/formatting.dart';
import 'package:worship_app_v2/widgets/bulletin/selectors/hymn_selector_widget.dart';
import '../../models/hymn.dart';


/// A stateless widget for displaying and selecting the response hymn.
class ResponseWidget extends StatelessWidget {
  final String title;
  final String? description;
  final Hymn? selectedHymn;
  final ValueChanged<Hymn?>? onHymnSelected;
  final bool readOnly;

  const ResponseWidget({
    super.key,
    this.title = 'RESPONSE',
    this.description = '',
    this.selectedHymn,
    this.onHymnSelected,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isEmptyReadOnly = readOnly && (selectedHymn == null || (selectedHymn?.title.trim().isEmpty ?? true));
    return Column(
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
        if (!isEmptyReadOnly)
          HymnSelectorWidget(
            type: HymnType.response,
            selectedHymn: selectedHymn,
            onHymnSelected: onHymnSelected ?? (_) {},
            hintText: 'Search for response hymn...',
            readOnly: readOnly,
          ),
      ],
    );
  }
}

