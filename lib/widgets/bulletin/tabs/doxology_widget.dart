import 'package:flutter/material.dart';
import 'package:worship_app_v2/utilities/formatting.dart';
import 'package:worship_app_v2/widgets/bulletin/selectors/hymn_selector_widget.dart';
import '../../../models/hymn.dart';

/// A stateless widget for displaying and selecting the doxology hymn.
class DoxologyWidget extends StatelessWidget {
  final String title;
  final String? description;
  final Hymn? selectedHymn;
  final ValueChanged<Hymn?>? onHymnSelected;
  final TextEditingController? controller;
  final bool readOnly;

  const DoxologyWidget({
    super.key,
    this.title = 'DOXOLOGY (625)',
    this.description = '',
    this.selectedHymn,
    this.onHymnSelected,
    this.controller,
    this.readOnly = false,
  });
  @override
  Widget build(BuildContext context) {
    final bool isEmptyReadOnly = readOnly && (selectedHymn == null || (selectedHymn?.title.trim().isEmpty ?? true));
    return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (false) FM.BuildHeading2(title),           
            if (description != null && description!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4.0, bottom: 8.0),
                child: Text(
                  description!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              
            if (isEmptyReadOnly) FM.BuildHeading2('DOXOLOGY (625)')
            else ...[
              HymnSelectorWidget(
                type: HymnType.doxology,
                selectedHymn: selectedHymn,
                onHymnSelected: onHymnSelected ?? (_) {},
                hintText: 'Search for doxology hymn...',
                readOnly: readOnly,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: controller,
                readOnly: readOnly,
                decoration: const InputDecoration(
                  labelText: 'Doxology Title',
                  hintText: 'Enter the doxology title...',
                  border: OutlineInputBorder(),
                ),
                style: readOnly
                    ? Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).disabledColor)
                    : null,
              ),
            ],
          ],
    );
  }
}

