import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:worship_app_v2/bloc/bulletin_form_bloc.dart';
import 'package:worship_app_v2/repositories/hymn_repository.dart';
import 'package:worship_app_v2/utilities/formatting.dart';
import '/models/hymn.dart';
enum HymnType{
  hymn,
  doxology,
  response,

}

class HymnSelectorWidget extends StatefulWidget {
  final Hymn? selectedHymn;
  final ValueChanged<Hymn?> onHymnSelected;
  final String? hintText;
  final bool required;
  final bool readOnly;
  final HymnType type;

  const HymnSelectorWidget({
    super.key,
    required this.onHymnSelected,
    this.selectedHymn,
    this.hintText,
    this.required = false,
    this.readOnly = false,
    this.type=HymnType.hymn
  });

  @override
  State<HymnSelectorWidget> createState() => _HymnSelectorWidgetState();
}

class _HymnSelectorWidgetState extends State<HymnSelectorWidget> {
  final TextEditingController _searchController = TextEditingController();
  List<Hymn> _filteredHymns = HymnRepository().getAllSongs();
  bool _isExpanded = false;
  String _headingLable="";
  @override
  void initState() {
    super.initState();
    if (widget.selectedHymn != null) {
      _searchController.text = widget.selectedHymn!.title + ' (' + widget.selectedHymn!.number.toString() + ')';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _buildHeadingLabel();
    final bool isEmptyReadOnly = widget.readOnly && widget.selectedHymn == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isEmptyReadOnly) _buildHeadingOrField(context),
        if (_isExpanded && !widget.readOnly) ...[
          const SizedBox(height: 8),
          _buildHymnList(context),
        ],
      ],
    );
  }

  Widget _buildHeadingOrField(BuildContext context) {
    if (widget.readOnly && widget.selectedHymn != null) {
      return _buildReadOnlyHeading();
    } else {
      return _buildEditableField();
    }
  }

  Widget _buildReadOnlyHeading() {
    return FM.BuildHeading2(
      widget.selectedHymn!.title + ' (' + widget.selectedHymn!.number.toString() + ')',
    );
  }

  Widget _buildEditableField() {
    return TextFormField(
      controller: _searchController,
      readOnly: widget.readOnly || !_isExpanded,
      decoration: widget.readOnly
          ? const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            )
          : InputDecoration(
              labelText: _headingLable + (widget.required ? ' *' : ''),
              hintText: _isExpanded ? (widget.hintText ?? 'Search hymns...') : 'Tap to select a hymn',
              border: const OutlineInputBorder(),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.selectedHymn != null)
                    const Icon(Icons.check_circle, color: Colors.green),
                  IconButton(
                    icon: Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
                    onPressed: widget.readOnly
                        ? null
                        : () {
                            setState(() {
                              _isExpanded = !_isExpanded;
                              if (_isExpanded) {
                                _searchController.clear();
                                _filteredHymns = HymnRepository().getAllSongs();
                              } else {
                                _searchController.text = widget.selectedHymn?.toString() ?? '';
                              }
                            });
                          },
                  ),
                ],
              ),
            ),
      onChanged: widget.readOnly ? null : (_isExpanded ? _onSearchChanged : null),
      validator: widget.readOnly
          ? null
          : (widget.required
              ? (value) {
                  if (widget.selectedHymn == null) {
                    return 'Please select a HYMN';
                  }
                  return null;
                }
              : null),
      style: widget.readOnly
          ? Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).disabledColor)
          : null,
    );
  }

  Widget _buildHymnList(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 300),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: _filteredHymns.length,
        itemBuilder: (context, index) {
          final hymn = _filteredHymns[index];
          final isSelected = widget.selectedHymn?.number == hymn.number;
          return ListTile(
            dense: true,
            leading: CircleAvatar(
              radius: 16,
              backgroundColor: isSelected
                  ? Theme.of(context).primaryColor
                  : Colors.grey.shade600,
              child: Text(
                hymn.number.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              hymn.title + ' (' + hymn.number.toString() + ')',
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Theme.of(context).primaryColor : null,
              ),
            ),
            trailing: isSelected ? const Icon(Icons.check, color: Colors.green) : null,
            onTap: () {
              _selectHymn(hymn);
            },
          );
        },
      ),
    );
  }

  void _onSearchChanged(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredHymns = HymnRepository().getAllSongs();
      } else {
        _filteredHymns = HymnRepository().searchSongs(query);
      }
    });
  }

  void _selectHymn(Hymn hymn) {
    setState(() {
      _searchController.text = hymn.toString();
      _isExpanded = false;
    });
    widget.onHymnSelected(hymn);
  }
  
  void _buildHeadingLabel() {
    switch (widget.type) {
      case HymnType.doxology:
        _headingLable = "DOXOLOGY";
        break;
      case HymnType.hymn:
        _headingLable = "HYMN";
        break;
      case HymnType.response:
        _headingLable = "RESPONSE";
        break;
    }
  }
}


class BuiltHymnSelectorWidget extends StatelessWidget {
  final int number;
  final String hymnControllerText;

  const BuiltHymnSelectorWidget({
    super.key,
    required this.number,
    required this.hymnControllerText,
  });

  @override
  Widget build(BuildContext context) {
    return HymnSelectorWidget(
      readOnly: false,
      hintText: 'Search for hymn $number...',
      selectedHymn: HymnRepository.parseHymnFromText(hymnControllerText),
      onHymnSelected: (hymn) {
        // Dispatch event to Bulletin Bloc
        context.read<BulletinFormBloc>().add(UpdateBulletinField(field: 'hymn$number', value: hymn?.title ?? ''));
      },
    );
  }
}