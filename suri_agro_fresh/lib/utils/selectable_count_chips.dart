import 'package:flutter/material.dart';

class SelectableCountChips extends StatefulWidget {
  final String commaSeparatedCounts;
  final Function(String) onSelected;

  const SelectableCountChips({super.key, required this.commaSeparatedCounts, required this.onSelected});

  @override
  SelectableCountChipsState createState() => SelectableCountChipsState();
}

class SelectableCountChipsState extends State<SelectableCountChips> {
  String? selectedCount;

  @override
  Widget build(BuildContext context) {
    final counts = widget.commaSeparatedCounts.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

    return Wrap(
      spacing: 8.0,
      children: counts.map((count) {
        final isSelected = count == selectedCount;
        return ChoiceChip(
          label: Text(count),
          selected: isSelected,
          onSelected: (bool selected) {
            setState(() {
              selectedCount = selected ? count : null;
            });
            widget.onSelected(selectedCount ?? '');
          },
          selectedColor: Colors.blueAccent,
          labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
        );
      }).toList(),
    );
  }
}
