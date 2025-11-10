import 'package:flutter/material.dart';

class CallToWorshipEditorWidget extends StatefulWidget {
  final String initialValue;
  final ValueChanged<String> onChanged;
  final bool required;

  const CallToWorshipEditorWidget({
    super.key,
    required this.initialValue,
    required this.onChanged,
    this.required = false,
  });

  @override
  State<CallToWorshipEditorWidget> createState() => _CallToWorshipEditorStateWidget();
}

class _CallToWorshipEditorStateWidget extends State<CallToWorshipEditorWidget> {
  @override
  void didUpdateWidget(covariant CallToWorshipEditorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only update the controller if the value changed from outside and is different from the current text
    if (widget.initialValue != oldWidget.initialValue &&
        widget.initialValue != _textController.text) {
      _textController.text = widget.initialValue;
    }
  }
  late TextEditingController _textController;
  List<List<String>> _tableData = [
    ['Pastor:', 'Welcome to worship this morning'],
    ['All:', 'We gather in the name of the Lord'],
    ['Pastor:', 'Let us prepare our hearts for worship'],
    ['All:', 'We come seeking God\'s presence'],
  ];
  bool _useTableFormat = true; // Default to table format
  bool _isShowingDialog = false;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.initialValue);
    
    // Check if initial value suggests table format or parse existing data
    if (widget.initialValue.contains('\t') || widget.initialValue.contains('|')) {
      _useTableFormat = true;
      _parseTextToTable(widget.initialValue);
    } else if (widget.initialValue.isNotEmpty) {
      _textController.text = widget.initialValue;
      _useTableFormat = false;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Call to Worship${widget.required ? ' *' : ''}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(width: 16),
            Switch(
              value: _useTableFormat,
              onChanged: (bool value) {
                if (_useTableFormat != value) {
                  setState(() {
                    _useTableFormat = value;
                    if (value) {
                      _convertTextToTable();
                    } else {
                      _convertTableToText();
                    }
                  });
                }
              },
            ),
            const SizedBox(width: 8),
            Text(_useTableFormat ? 'Table Format' : 'Text Format'),
          ],
        ),
        const SizedBox(height: 8),
        _useTableFormat ? _buildTableEditor() : _buildTextEditor(),
      ],
    );
  }

  Widget _buildTableEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DataTable(
            columnSpacing: 20,
            headingRowHeight: 20,
            dataRowMinHeight: 20,
            dataRowMaxHeight: 50,
            columns: const [
              DataColumn(
                label: Text(
                  'Speaker',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DataColumn(
                label: Text(
                  'Text',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
            rows: _tableData.asMap().entries.map((entry) {
              int index = entry.key;
              List<String> row = entry.value;
              
              return DataRow(
                cells: [
                  DataCell(
                    SizedBox(
                      width: 120,
                      child: _buildEditableCell(
                        row[0], 
                        (value) {
                          _tableData[index][0] = value;
                          _notifyChanges();
                        },
                        hintText: 'Pastor:',
                        maxLines: 1,
                      ),
                    ),
                  ),
                  DataCell(
                    SizedBox(
                      width: 300,
                      child: _buildEditableCell(
                        row[1], 
                        (value) {
                          _tableData[index][1] = value;
                          _notifyChanges();
                        },
                        hintText: 'Enter worship text...',
                        maxLines: 2,
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _addTableRow,
              icon: const Icon(Icons.add),
              label: const Text('Add Row'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            if (_tableData.length > 1)
              ElevatedButton.icon(
                onPressed: _removeTableRow,
                icon: const Icon(Icons.remove),
                label: const Text('Remove Row'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
          ],
        ),
        //_buildTableTips(),
      ],
    );
  }

  Widget _buildTextEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _textController,
          maxLines: null,
          minLines: 6,
          keyboardType: TextInputType.multiline,
          style: const TextStyle(
            fontFamily: 'Courier New',
            fontSize: 14,
          ),
          decoration: InputDecoration(
            labelText: 'Call to Worship${widget.required ? ' *' : ''}',
            border: const OutlineInputBorder(),
            filled: true,
            hintText: 'Paste your table content here. Use spaces or tabs to align columns.',
            alignLabelWithHint: true,
            contentPadding: const EdgeInsets.all(16),
          ),
          validator: widget.required ? (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter Call to Worship';
            }
            return null;
          } : null,
          onChanged: (value) {
            // If user is pasting or typing in text mode, auto-detect if it looks like a table
            if (!_useTableFormat && _looksLikeTable(value)) {
              // Auto-suggest switching to table format
              _showTableConversionDialog(context, value);
            } else {
              widget.onChanged(value);
            }
          },
        ),
        const SizedBox(height: 8),
        _buildTextTips(),
      ],
    );
  }

  Widget _buildEditableCell(String value, Function(String) onChanged, {String? hintText, int? maxLines}) {
    return SizedBox(
      width: double.infinity,
      child: TextFormField(
        initialValue: value,
        maxLines: maxLines,
        minLines: 1,
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(8),
          hintText: hintText,
          hintStyle: TextStyle(
            color: Colors.grey[400],
            fontSize: 12,
          ),
        ),
        style: const TextStyle(fontSize: 14),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildTableTips() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Table Editor Tips:',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '• Speaker column: Pastor, All, Reader, Soloist, etc.\n'
            '• Text column: Words spoken or sung by that person/group\n'
            '• Click "Add Row" to add more speakers or responses\n'
            '• Switch to "Text Format" to paste from Word documents',
            style: TextStyle(
              fontSize: 12,
              color: Colors.blue.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextTips() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Formatting Tips:',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '• Tables will display with monospace font for better alignment\n'
            '• Use tabs or multiple spaces between columns\n'
            '• Press Enter for new rows\n'
            '• Copy-paste from Word documents supported',
            style: TextStyle(
              fontSize: 12,
              color: Colors.blue.shade700,
            ),
          ),
        ],
      ),
    );
  }

  void _addTableRow() {
    setState(() {
      _tableData.add(['Pastor:', '']);
      _notifyChanges();
    });
  }

  void _removeTableRow() {
    if (_tableData.length > 1) {
      setState(() {
        _tableData.removeLast();
        _notifyChanges();
      });
    }
  }

  void _convertTextToTable() {
    String text = _textController.text;
    if (text.isEmpty) return;

    _parseTextToTable(text);
    _notifyChanges();
  }

  void _convertTableToText() {
    String text = _getTableAsText();
    _textController.text = text;
    widget.onChanged(text);
  }

  void _parseTextToTable(String text) {
    List<List<String>> newTable = [];
    List<String> lines = text.split('\n');
    
    // Common speaker names and patterns
    final speakerPatterns = [
      'Pastor', 'All', 'Congregation', 'People', 'Everyone', 'Leader', 
      'Minister', 'Reader', 'Liturgist', 'Soloist', 'Choir', 'Worship Leader',
      'Voice', 'Response', 'Unison', 'Together', 'Assembly'
    ];
    
    for (String line in lines) {
      if (line.trim().isEmpty) continue;
      
      String cleanLine = line.trim();
      List<String> parts = [];
      
      // Method 1: Handle tab-separated content (from Word tables)
      if (cleanLine.contains('\t')) {
        parts = cleanLine.split('\t').where((part) => part.trim().isNotEmpty).toList();
      }
      // Method 2: Handle multiple spaces (from formatted text)
      else if (cleanLine.contains(RegExp(r'\s{3,}'))) {
        parts = cleanLine.split(RegExp(r'\s{3,}')).where((part) => part.trim().isNotEmpty).toList();
      }
      // Method 3: Handle colon separation
      else if (cleanLine.contains(':')) {
        int colonIndex = cleanLine.indexOf(':');
        String beforeColon = cleanLine.substring(0, colonIndex).trim();
        String afterColon = cleanLine.substring(colonIndex + 1).trim();
        
        if (beforeColon.isNotEmpty && afterColon.isNotEmpty) {
          parts = ['$beforeColon:', afterColon];
        }
      }
      // Method 4: Smart speaker detection using AI-like pattern matching
      else {
        String? detectedSpeaker = _detectSpeaker(cleanLine, speakerPatterns);
        if (detectedSpeaker != null) {
          // Found a speaker pattern
          String remainingText = cleanLine.substring(detectedSpeaker.length).trim();
          if (remainingText.startsWith(':')) {
            remainingText = remainingText.substring(1).trim();
          }
          parts = ['$detectedSpeaker:', remainingText];
        } else {
          // Check if this looks like a continuation or response
          if (_isLikelyResponse(cleanLine)) {
            parts = ['All:', cleanLine];
          } else {
            // Default to empty speaker (continuation line)
            parts = ['', cleanLine];
          }
        }
      }
      
      // Clean and add the parsed parts
      if (parts.length >= 2) {
        String speaker = parts[0].trim();
        String text = parts.sublist(1).join(' ').trim();
        
        // Ensure speaker ends with colon if it's a recognized speaker
        if (speaker.isNotEmpty && !speaker.endsWith(':') && 
            speakerPatterns.any((pattern) => speaker.toLowerCase().contains(pattern.toLowerCase()))) {
          speaker += ':';
        }
        
        newTable.add([speaker, text]);
      } else if (parts.length == 1) {
        // Single part - try to determine if it's a speaker or text
        String singlePart = parts[0].trim();
        if (singlePart.length < 20 && speakerPatterns.any((pattern) => 
            singlePart.toLowerCase().contains(pattern.toLowerCase()))) {
          // Likely a speaker
          newTable.add([singlePart.endsWith(':') ? singlePart : '$singlePart:', '']);
        } else {
          // Likely text
          newTable.add(['', singlePart]);
        }
      }
    }
    
    // Post-processing: merge continuation lines and fix common issues
    newTable = _postProcessTable(newTable);
    
    if (newTable.isEmpty) {
      newTable = [['Pastor:', 'Welcome to worship this morning']];
    }
    
    setState(() {
      _tableData = newTable;
    });
  }

  String? _detectSpeaker(String line, List<String> speakerPatterns) {
    // Check if line starts with a speaker pattern
    for (String pattern in speakerPatterns) {
      if (line.toLowerCase().startsWith(pattern.toLowerCase())) {
        // Make sure it's followed by a space, colon, or end of string
        int patternEnd = pattern.length;
        if (patternEnd >= line.length) return pattern;
        
        String nextChar = line[patternEnd];
        if (nextChar == ':' || nextChar == ' ' || nextChar == '\t') {
          return pattern;
        }
      }
    }
    
    // Check for numbered speakers (e.g., "1.", "2.", "Voice 1", etc.)
    if (RegExp(r'^\d+[\.\)]\s*').hasMatch(line) || 
        RegExp(r'^(Voice|Reader|Person)\s*\d+', caseSensitive: false).hasMatch(line)) {
      String match = RegExp(r'^[^:]*').stringMatch(line) ?? '';
      if (match.length < 20) return match.trim();
    }
    
    return null;
  }

  bool _isLikelyResponse(String line) {
    // Patterns that suggest this is a congregational response
    final responsePatterns = [
      'amen', 'thanks be to god', 'praise the lord', 'hallelujah',
      'we believe', 'we will', 'we are', 'we gather', 'we come',
      'our father', 'lord have mercy', 'christ have mercy'
    ];
    
    String lowerLine = line.toLowerCase();
    return responsePatterns.any((pattern) => lowerLine.contains(pattern));
  }

  List<List<String>> _postProcessTable(List<List<String>> table) {
    List<List<String>> processed = [];
    
    for (int i = 0; i < table.length; i++) {
      List<String> currentRow = table[i];
      String speaker = currentRow[0];
      String text = currentRow[1];
      
      // If speaker is empty and this isn't the first row, it might be a continuation
      if (speaker.isEmpty && processed.isNotEmpty) {
        // Check if previous row has same speaker pattern or if this should continue
        List<String> lastRow = processed.last;
        if (text.isNotEmpty) {
          // Append to previous row's text or create new row with inferred speaker
          if (lastRow[1].isNotEmpty) {
            lastRow[1] += ' $text';
          } else {
            processed.add(['All:', text]); // Default assumption for continuation
          }
        }
      } else {
        processed.add([speaker, text]);
      }
    }
    
    return processed;
  }

  String _getTableAsText() {
    String result = '';
    for (List<String> row in _tableData) {
      if (row[0].isNotEmpty || row[1].isNotEmpty) {
        result += '${row[0]}\t${row[1]}\n';
      }
    }
    return result.trim();
  }

  void _notifyChanges() {
    String currentValue = _useTableFormat ? _getTableAsText() : _textController.text;
    if (currentValue != widget.initialValue) {
      widget.onChanged(currentValue);
    }
  }

  String get currentValue {
    return _useTableFormat ? _getTableAsText() : _textController.text;
  }

  bool _looksLikeTable(String text) {
    // Check if the text has characteristics of a Word table or formatted content
    int tabCount = '\t'.allMatches(text).length;
    int colonLines = text.split('\n').where((line) => line.contains(':')).length;
    int totalLines = text.split('\n').where((line) => line.trim().isNotEmpty).length;
    
    // Looks like a table if:
    // - Has multiple tabs
    // - Multiple lines with colons
    // - Has speaker patterns
    return (tabCount >= 2) || 
           (colonLines >= 2) || 
           (totalLines >= 2 && _hasCommonSpeakerPatterns(text));
  }

  bool _hasCommonSpeakerPatterns(String text) {
    final speakerPatterns = ['Pastor', 'All', 'Congregation', 'People', 'Leader'];
    String lowerText = text.toLowerCase();
    int patternCount = speakerPatterns.where((pattern) => 
        lowerText.contains(pattern.toLowerCase())).length;
    return patternCount >= 2;
  }

  void _showTableConversionDialog(BuildContext context, String text) {
    // Debounce multiple calls
    if (_isShowingDialog) return;
    _isShowingDialog = true;
    // Schedule on the next microtask and guard against the State being
    // unmounted while we wait. Don't use the captured BuildContext after
    // an async gap without checking `mounted`.
    if (!mounted) {
      _isShowingDialog = false;
      return;
    }

    // Show the dialog immediately (synchronously) and handle the result
    // via .then so we avoid awaiting across an async gap while still
    // using the provided BuildContext safely.
    showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Table Format Detected'),
          content: const Text(
            'It looks like you pasted a table. Would you like to switch to table format for better editing?'
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: const Text('Keep Text'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: const Text('Switch to Table'),
            ),
          ],
        );
      },
    ).then((result) {
      if (!mounted) {
        _isShowingDialog = false;
        return;
      }

      if (result == true) {
        setState(() {
          _useTableFormat = true;
          _parseTextToTable(text);
        });
      }

      _isShowingDialog = false;
    });
  }
}