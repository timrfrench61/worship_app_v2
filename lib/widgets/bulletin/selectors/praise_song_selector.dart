import 'package:flutter/material.dart';
import 'package:worship_app_v2/repositories/praise_song_repository.dart';
import 'package:worship_app_v2/utilities/formatting.dart';
import '/models/praise_song.dart';


class PraiseSongSelector extends StatefulWidget {
  final String label;
  final PraiseSong? selectedPraiseSong;
  final ValueChanged<PraiseSong?> onPraiseSongSelected;
  final String? hintText;
  final bool required;
  final bool readOnly;

  const PraiseSongSelector({
    super.key,
    required this.label,
    required this.onPraiseSongSelected,
    this.selectedPraiseSong,
    this.hintText,
    this.required = false,
    this.readOnly = false,
  });

  @override
  State<PraiseSongSelector> createState() => _PraiseSongSelectorState();
}

class _PraiseSongSelectorState extends State<PraiseSongSelector> {
  final TextEditingController _searchController = TextEditingController();
  List<PraiseSong> _filteredPraiseSongs = PraiseSongRepository().getAllSongs();
  bool _isExpanded = false;


  @override
  void initState() {
    super.initState();
    _setSearchControllerText();
  }

  @override
  void didUpdateWidget(covariant PraiseSongSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update the text if the selectedPraiseSong changes
    if (widget.selectedPraiseSong?.id != oldWidget.selectedPraiseSong?.id) {
      _setSearchControllerText();
    }
  }

  void _setSearchControllerText() {
    if (widget.selectedPraiseSong != null) {
      _searchController.text = widget.selectedPraiseSong!.title + ' (' + widget.selectedPraiseSong!.pageNumber.toString() + ')';
    } else {
      _searchController.text = '';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEmptyReadOnly = widget.readOnly && widget.selectedPraiseSong == null;
    if (widget.readOnly) {
      // Read-only display with info button
      return Row(
        children: [
          Expanded(
            child: widget.selectedPraiseSong != null
                ? FM.BuildHeading2(
                    widget.selectedPraiseSong!.title + ' (' + widget.selectedPraiseSong!.pageNumber.toString() + ')'
                  )
                : FM.BuildHeading2('No song selected'),
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'View Praise Song Details',
            onPressed: widget.selectedPraiseSong != null
                ? () {
                    Navigator.pushNamed(
                      context,
                      '/songbook-filtered',
                      arguments: {'songIds': [widget.selectedPraiseSong!.id]},
                    );
                  }
                : null,
          ),
        ],
      );
    }
    // Otherwise, always show the selector UI
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isEmptyReadOnly)
          TextFormField(
            controller: _searchController,
            readOnly: !_isExpanded,
            decoration: InputDecoration(
              labelText: widget.label + (widget.required ? ' *' : ''),
              hintText: _isExpanded ? (widget.hintText ?? 'Search Praise Songs...') : 'Tap to select a PraiseSong',
              border: const OutlineInputBorder(),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.selectedPraiseSong != null)
                    const Icon(Icons.check_circle, color: Colors.green),
                  IconButton(
                    icon: Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
                    onPressed: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                        if (_isExpanded) {
                          _searchController.clear();
                          _filteredPraiseSongs = PraiseSongRepository().getAllSongs();
                        } else {
                          _setSearchControllerText();
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
            onChanged: _isExpanded ? _onSearchChanged : null,
            validator: widget.required
                ? (value) {
                    if (widget.selectedPraiseSong == null) {
                      return 'Please select a ${widget.label.toLowerCase()}';
                    }
                    return null;
                  }
                : null,
          ),
        if (_isExpanded) ...[
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 300),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _filteredPraiseSongs.length,
              itemBuilder: (context, index) {
                final PraiseSong = _filteredPraiseSongs[index];
                final isSelected = widget.selectedPraiseSong?.id == PraiseSong.id;
                return ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: isSelected
                        ? Theme.of(context).primaryColor
                        : Colors.grey.shade600,
                    child: Text(
                      PraiseSong.id.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    PraiseSong.title + ' (' + PraiseSong.id.toString() + ')',
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Theme.of(context).primaryColor : null,
                    ),
                  ),
                  trailing: isSelected ? const Icon(Icons.check, color: Colors.green) : null,
                  onTap: () {
                    _selectPraiseSong(PraiseSong);
                  },
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  void _onSearchChanged(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredPraiseSongs = PraiseSongRepository().getAllSongs();
      } else {
        _filteredPraiseSongs = PraiseSongRepository().searchSongs(query);
      }
    });
  }

  void _selectPraiseSong(PraiseSong PraiseSong) {
    setState(() {
      _searchController.text = PraiseSong.toString();
      _isExpanded = false;
    });
    widget.onPraiseSongSelected(PraiseSong);
  }
}