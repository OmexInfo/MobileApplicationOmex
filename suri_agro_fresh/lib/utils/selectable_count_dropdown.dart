import 'package:flutter/material.dart';

class SelectableCountDropdown extends StatefulWidget {
  final String commaSeparatedCounts;
  final Function(String) onSelected;

  const SelectableCountDropdown({
    super.key,
    required this.commaSeparatedCounts,
    required this.onSelected,
  });

  @override
  SelectableCountDropdownState createState() => SelectableCountDropdownState();
}

class SelectableCountDropdownState extends State<SelectableCountDropdown> {
  String? selectedCount;

  @override
  Widget build(BuildContext context) {
    final counts = widget.commaSeparatedCounts
        .split('~|~')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (counts.length == 1 && selectedCount == null) {
      selectedCount = counts.first;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onSelected(selectedCount!);
      });
    }

    return DropdownButtonFormField<String>(
      isExpanded: true,
      value: selectedCount,
      decoration: InputDecoration(
        labelText: 'Select count',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      items: counts.map((count) {
        return DropdownMenuItem<String>(value: count, child: Text(count));
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedCount = value;
        });
        widget.onSelected(value ?? '');
      },
    );
  }
}
