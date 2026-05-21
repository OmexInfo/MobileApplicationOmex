// import 'package:flutter/material.dart';
//
// import 'app_color.dart';
//
// class SimpleSearchableDropdown<T> extends StatefulWidget {
//   final String? labelText;
//   final String? hintText;
//   final T? value;
//   final List<T> items;
//   final ValueChanged<T?>? onChanged;
//   final String? Function(T?)? validator;
//   final String Function(T) displayText;
//   final bool enabled;
//
//   const SimpleSearchableDropdown({
//     super.key,
//     this.labelText,
//     this.hintText,
//     required this.items,
//     required this.displayText,
//     this.value,
//     this.onChanged,
//     this.validator,
//     this.enabled = true,
//   });
//
//   @override
//   State<SimpleSearchableDropdown<T>> createState() => _SimpleSearchableDropdownState<T>();
// }
//
// class _SimpleSearchableDropdownState<T> extends State<SimpleSearchableDropdown<T>> {
//   final TextEditingController _controller = TextEditingController();
//   final TextEditingController _searchController = TextEditingController();
//   final FocusNode _focusNode = FocusNode();
//   final LayerLink _layerLink = LayerLink();
//
//   OverlayEntry? _overlayEntry;
//   bool _isDropdownOpen = false;
//   List<T> _filteredItems = [];
//
//   @override
//   void initState() {
//     super.initState();
//     _filteredItems = widget.items;
//     _updateText();
//     _focusNode.addListener(_onFocusChanged);
//   }
//
//   @override
//   void didUpdateWidget(SimpleSearchableDropdown<T> oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.value != widget.value) {
//       _updateText();
//     }
//     if (oldWidget.items != widget.items) {
//       _filteredItems = widget.items;
//       if (_isDropdownOpen) {
//         _updateOverlay();
//       }
//     }
//   }
//
//   void _updateText() {
//     _controller.text = widget.value != null ? widget.displayText(widget.value as T) : '';
//   }
//
//   void _onFocusChanged() {
//     if (!_focusNode.hasFocus && _isDropdownOpen) {
//       _hideDropdown();
//     }
//   }
//
//   void _filterItems(String query) {
//     setState(() {
//       if (query.isEmpty) {
//         _filteredItems = widget.items;
//       } else {
//         _filteredItems = widget.items.where((item) {
//           return widget.displayText(item).toLowerCase().contains(query.toLowerCase());
//         }).toList();
//       }
//     });
//     _updateOverlay();
//   }
//
//   void _showDropdown() {
//     if (_isDropdownOpen || !widget.enabled) return;
//
//     _searchController.clear();
//     _filteredItems = widget.items;
//     _isDropdownOpen = true;
//     _overlayEntry = _createOverlayEntry();
//     Overlay.of(context).insert(_overlayEntry!);
//   }
//
//   void _hideDropdown() {
//     if (!_isDropdownOpen) return;
//
//     _isDropdownOpen = false;
//     _overlayEntry?.remove();
//     _overlayEntry = null;
//     _searchController.clear();
//   }
//
//   void _updateOverlay() {
//     if (_overlayEntry != null) {
//       _overlayEntry!.markNeedsBuild();
//     }
//   }
//
//   OverlayEntry _createOverlayEntry() {
//     final RenderBox renderBox = context.findRenderObject() as RenderBox;
//     final size = renderBox.size;
//     final offset = renderBox.localToGlobal(Offset.zero);
//     final screenHeight = MediaQuery.of(context).size.height;
//
//     final spaceBelow = screenHeight - offset.dy - size.height;
//     final spaceAbove = offset.dy;
//
//     final shouldOpenUpwards = spaceBelow < 200 && spaceAbove > spaceBelow;
//     final maxHeight = shouldOpenUpwards ? (spaceAbove - 20).clamp(100.0, 300.0) : (spaceBelow - 20).clamp(100.0, 300.0);
//
//     return OverlayEntry(
//       builder: (context) => Stack(
//         children: [
//           // Transparent barrier to detect taps outside dropdown
//           Positioned.fill(
//             child: GestureDetector(
//               onTap: () {
//                 _hideDropdown();
//                 _focusNode.unfocus();
//               },
//               behavior: HitTestBehavior.translucent,
//               child: Container(),
//             ),
//           ),
//           Positioned(
//             left: offset.dx,
//             top: shouldOpenUpwards ? offset.dy - maxHeight - 8 : offset.dy + size.height + 4,
//             width: size.width,
//             child: CompositedTransformFollower(
//               link: _layerLink,
//               showWhenUnlinked: false,
//               child: Material(
//                 elevation: 8,
//                 borderRadius: BorderRadius.circular(8),
//                 color: Colors.white,
//                 child: Container(
//                   constraints: BoxConstraints(maxHeight: maxHeight),
//                   decoration: BoxDecoration(
//                     border: Border.all(color: Colors.grey[300]!),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       // Search field
//                       Padding(
//                         padding: const EdgeInsets.all(8.0),
//                         child: TextField(
//                           controller: _searchController,
//                           decoration: InputDecoration(
//                             hintText: 'Search...',
//                             prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey[600]),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(6),
//                               borderSide: BorderSide(color: Colors.grey[300]!),
//                             ),
//                             contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
//                             isDense: true,
//                           ),
//                           style: const TextStyle(fontSize: 14),
//                           onChanged: _filterItems,
//                           autofocus: true,
//                         ),
//                       ),
//                       // Divider
//                       Divider(height: 1, color: Colors.grey[300]),
//                       // Items list
//                       Flexible(
//                         child: _filteredItems.isEmpty
//                             ? const Padding(
//                                 padding: EdgeInsets.all(16.0),
//                                 child: Text(
//                                   'No items found',
//                                   style: TextStyle(color: Colors.grey, fontSize: 14),
//                                   textAlign: TextAlign.center,
//                                 ),
//                               )
//                             : ListView.builder(
//                                 shrinkWrap: true,
//                                 itemCount: _filteredItems.length,
//                                 padding: EdgeInsets.zero,
//                                 itemBuilder: (context, index) {
//                                   final item = _filteredItems[index];
//                                   final isSelected = widget.value == item;
//
//                                   return InkWell(
//                                     onTap: () {
//                                       widget.onChanged?.call(item);
//                                       _hideDropdown();
//                                       _focusNode.unfocus();
//                                     },
//                                     child: Container(
//                                       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//
//                                       child: Row(
//                                         children: [
//                                           Expanded(
//                                             child: Text(
//                                               widget.displayText(item),
//                                               style: TextStyle(
//                                                 fontSize: 14,
//                                                 fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
//                                                 color: isSelected ? Theme.of(context).primaryColor : Colors.black87,
//                                               ),
//                                             ),
//                                           ),
//                                           if (isSelected) Icon(Icons.check, size: 18, color: Theme.of(context).primaryColor),
//                                         ],
//                                       ),
//                                     ),
//                                   );
//                                 },
//                               ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _hideDropdown();
//     _controller.dispose();
//     _searchController.dispose();
//     _focusNode.removeListener(_onFocusChanged);
//     _focusNode.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return CompositedTransformTarget(
//       link: _layerLink,
//       child: GestureDetector(
//         onTapDown: (_) {
//           if (_isDropdownOpen) {
//             _hideDropdown();
//           } else {
//             _showDropdown();
//           }
//         },
//         child: AbsorbPointer(
//           child: TextFormField(
//             controller: _controller,
//             focusNode: _focusNode,
//             enabled: widget.enabled,
//             decoration: InputDecoration(
//               labelText: widget.labelText,
//               labelStyle: TextStyle(color: Colors.grey.shade400, fontSize: 16),
//               border: const OutlineInputBorder(),
//               contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//               suffixIcon: Icon(_isDropdownOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: widget.enabled ? null : Colors.grey),
//               hintText: widget.enabled ? '--select--' : null,
//             ),
//             style: TextStyle(color: widget.enabled ? Colors.black87 : Colors.grey),
//             validator: (value) => widget.validator?.call(widget.value),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class SimpleSearchableDropdown2<T> extends StatefulWidget {
//   final String? labelText;
//   final String? hintText;
//   final T? value;
//   final List<T> items;
//   final ValueChanged<T?>? onChanged;
//   final String? Function(T?)? validator;
//   final String Function(T) displayText;
//   final bool enabled;
//
//   const SimpleSearchableDropdown2({
//     super.key,
//     this.labelText,
//     this.hintText,
//     required this.items,
//     required this.displayText,
//     this.value,
//     this.onChanged,
//     this.validator,
//     this.enabled = true,
//   });
//
//   @override
//   State<SimpleSearchableDropdown2<T>> createState() => _SimpleSearchableDropdownState2<T>();
// }
//
// class _SimpleSearchableDropdownState2<T> extends State<SimpleSearchableDropdown2<T>> {
//   final TextEditingController _controller = TextEditingController();
//   final TextEditingController _searchController = TextEditingController();
//   final FocusNode _focusNode = FocusNode();
//   final LayerLink _layerLink = LayerLink();
//
//   OverlayEntry? _overlayEntry;
//   bool _isDropdownOpen = false;
//   List<T> _filteredItems = [];
//
//   @override
//   void initState() {
//     super.initState();
//     _filteredItems = widget.items;
//     _updateText();
//     _focusNode.addListener(_onFocusChanged);
//   }
//
//   @override
//   void didUpdateWidget(SimpleSearchableDropdown2<T> oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.value != widget.value) {
//       _updateText();
//     }
//     if (oldWidget.items != widget.items) {
//       _filteredItems = widget.items;
//       if (_isDropdownOpen) {
//         _updateOverlay();
//       }
//     }
//   }
//
//   void _updateText() {
//     _controller.text = widget.value != null ? widget.displayText(widget.value as T) : '';
//   }
//
//   void _onFocusChanged() {
//     if (!_focusNode.hasFocus && _isDropdownOpen) {
//       _hideDropdown();
//     }
//   }
//
//   void _filterItems(String query) {
//     setState(() {
//       if (query.isEmpty) {
//         _filteredItems = widget.items;
//       } else {
//         _filteredItems = widget.items.where((item) {
//           return widget.displayText(item).toLowerCase().contains(query.toLowerCase());
//         }).toList();
//       }
//     });
//     _updateOverlay();
//   }
//
//   void _showDropdown() {
//     if (_isDropdownOpen || !widget.enabled) return;
//
//     _searchController.clear();
//     _filteredItems = widget.items;
//     _isDropdownOpen = true;
//     _overlayEntry = _createOverlayEntry();
//     Overlay.of(context).insert(_overlayEntry!);
//   }
//
//   void _hideDropdown() {
//     if (!_isDropdownOpen) return;
//
//     _isDropdownOpen = false;
//     _overlayEntry?.remove();
//     _overlayEntry = null;
//     _searchController.clear();
//   }
//
//   void _updateOverlay() {
//     if (_overlayEntry != null) {
//       _overlayEntry!.markNeedsBuild();
//     }
//   }
//
//   OverlayEntry _createOverlayEntry() {
//     final RenderBox renderBox = context.findRenderObject() as RenderBox;
//     final size = renderBox.size;
//     final offset = renderBox.localToGlobal(Offset.zero);
//     final screenHeight = MediaQuery.of(context).size.height;
//
//     final spaceBelow = screenHeight - offset.dy - size.height;
//     final spaceAbove = offset.dy;
//
//     final shouldOpenUpwards = spaceBelow < 200 && spaceAbove > spaceBelow;
//     final maxHeight = shouldOpenUpwards ? (spaceAbove - 20).clamp(100.0, 300.0) : (spaceBelow - 20).clamp(100.0, 300.0);
//
//     return OverlayEntry(
//       builder: (context) => Stack(
//         children: [
//           // Transparent barrier to detect taps outside dropdown
//           Positioned.fill(
//             child: GestureDetector(
//               onTap: () {
//                 _hideDropdown();
//                 _focusNode.unfocus();
//               },
//               behavior: HitTestBehavior.translucent,
//               child: Container(),
//             ),
//           ),
//           Positioned(
//             left: offset.dx,
//             top: shouldOpenUpwards ? offset.dy - maxHeight - 8 : offset.dy + size.height + 4,
//             width: size.width,
//             child: CompositedTransformFollower(
//               link: _layerLink,
//               showWhenUnlinked: false,
//               child: Material(
//                 elevation: 0,
//                 borderRadius: BorderRadius.circular(12),
//                 child: Container(
//                   constraints: BoxConstraints(maxHeight: maxHeight),
//                   decoration: BoxDecoration(
//                     border: Border.all(color: const Color(0xFFE5E7EB)),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       // Search field
//                       Padding(
//                         padding: const EdgeInsets.all(8.0),
//                         child: TextField(
//                           controller: _searchController,
//                           decoration: InputDecoration(
//                             hintText: 'Search...',
//                             prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey[600]),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),
//                               borderSide: BorderSide(color: const Color(0xFFE5E7EB)),
//                             ),
//                             enabledBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),
//                               borderSide: BorderSide(color: const Color(0xFFE5E7EB)),
//                             ),
//                             focusedBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),
//                               borderSide: const BorderSide(color: AppColors.primaryColor, width: 2),
//                             ),
//                             filled: true,
//                             fillColor: AppColors.softGrey,
//                             contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//                           ),
//                           style: const TextStyle(fontSize: 14),
//                           onChanged: _filterItems,
//                           autofocus: true,
//                         ),
//                       ),
//                       // Divider
//                       Divider(height: 1, color: const Color(0xFFE5E7EB)),
//                       // Items list
//                       Flexible(
//                         child: _filteredItems.isEmpty
//                             ? const Padding(
//                                 padding: EdgeInsets.all(16.0),
//                                 child: Text(
//                                   'No items found',
//                                   style: TextStyle(color: Colors.grey, fontSize: 14),
//                                   textAlign: TextAlign.center,
//                                 ),
//                               )
//                             : ListView.builder(
//                                 shrinkWrap: true,
//                                 itemCount: _filteredItems.length,
//                                 padding: EdgeInsets.zero,
//                                 itemBuilder: (context, index) {
//                                   final item = _filteredItems[index];
//                                   final isSelected = widget.value == item;
//
//                                   return InkWell(
//                                     onTap: () {
//                                       widget.onChanged?.call(item);
//                                       _hideDropdown();
//                                       _focusNode.unfocus();
//                                     },
//                                     child: Container(
//                                       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                                       child: Row(
//                                         children: [
//                                           Expanded(
//                                             child: _buildDisplayText(
//                                               widget.displayText(item),
//                                               isSelected,
//                                               context,
//                                             ),
//                                           ),
//                                           if (isSelected) Icon(Icons.check, size: 18, color: Theme.of(context).primaryColor),
//                                         ],
//                                       ),
//                                     ),
//                                   );
//                                 },
//                               ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // Helper method to build text with red "(Suspended)"
//   Widget _buildDisplayText(String text, bool isSelected, BuildContext context) {
//     final suspendedPattern = RegExp(r'\(Suspended\)', caseSensitive: false);
//     final match = suspendedPattern.firstMatch(text);
//
//     if (match == null) {
//       // No "(Suspended)" found, return normal text
//       return Text(
//         text,
//         style: TextStyle(
//           fontSize: 14,
//           fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
//           color: isSelected ? Theme.of(context).primaryColor : Colors.black87,
//         ),
//       );
//     }
//
//     // Split text around "(Suspended)"
//     final beforeSuspended = text.substring(0, match.start);
//     final suspended = text.substring(match.start, match.end);
//     final afterSuspended = text.substring(match.end);
//
//     return RichText(
//       text: TextSpan(
//         style: TextStyle(
//           fontSize: 14,
//           fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
//           color: isSelected ? Theme.of(context).primaryColor : Colors.black87,
//         ),
//         children: [
//           TextSpan(text: beforeSuspended),
//           TextSpan(
//             text: suspended,
//             style: const TextStyle(color: Colors.grey),
//           ),
//           TextSpan(text: afterSuspended),
//         ],
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _hideDropdown();
//     _controller.dispose();
//     _searchController.dispose();
//     _focusNode.removeListener(_onFocusChanged);
//     _focusNode.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return CompositedTransformTarget(
//       link: _layerLink,
//       child: GestureDetector(
//         onTapDown: (_) {
//           if (_isDropdownOpen) {
//             _hideDropdown();
//           } else {
//             _showDropdown();
//           }
//         },
//         child: AbsorbPointer(
//           child: TextFormField(
//             controller: _controller,
//             focusNode: _focusNode,
//             enabled: widget.enabled,
//             decoration: InputDecoration(
//               labelText: widget.labelText,
//               labelStyle: TextStyle(color: Colors.black87, fontSize: 16),
//               hintText: widget.enabled ? '--select--' : null,
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide(color: const Color(0xFFE5E7EB)),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide(color: const Color(0xFFE5E7EB)),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: const BorderSide(color: AppColors.primaryColor, width: 2),
//               ),
//               filled: true,
//               fillColor: AppColors.softGrey,
//               contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//             ),
//             style: TextStyle(color: widget.enabled ? Colors.black87 : Colors.grey),
//             validator: (value) => widget.validator?.call(widget.value),
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';

import 'app_color.dart';

class SimpleSearchableDropdown<T> extends StatefulWidget {
  final String? labelText;
  final String? hintText;
  final T? value;
  final List<T> items;
  final ValueChanged<T?>? onChanged;
  final String? Function(T?)? validator;
  final String Function(T) displayText;
  final bool enabled;

  const SimpleSearchableDropdown({
    super.key,
    this.labelText,
    this.hintText,
    required this.items,
    required this.displayText,
    this.value,
    this.onChanged,
    this.validator,
    this.enabled = true,
  });

  @override
  State<SimpleSearchableDropdown<T>> createState() => _SimpleSearchableDropdownState<T>();
}

class _SimpleSearchableDropdownState<T> extends State<SimpleSearchableDropdown<T>> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();

  OverlayEntry? _overlayEntry;
  bool _isDropdownOpen = false;
  List<T> _filteredItems = [];

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    _updateText();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(SimpleSearchableDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _updateText();
    }
    if (oldWidget.items != widget.items) {
      _filteredItems = widget.items;
      if (_isDropdownOpen) {
        _updateOverlay();
      }
    }
  }

  void _updateText() {
    _controller.text = widget.value != null ? widget.displayText(widget.value as T) : '';
  }

  void _onFocusChanged() {
    if (!_focusNode.hasFocus && _isDropdownOpen) {
      _hideDropdown();
    }
  }

  void _filterItems(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredItems = widget.items;
      } else {
        _filteredItems = widget.items.where((item) {
          return widget.displayText(item).toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
    _updateOverlay();
  }

  void _showDropdown() {
    if (_isDropdownOpen || !widget.enabled) return;

    _searchController.clear();
    _filteredItems = widget.items;
    _isDropdownOpen = true;
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _hideDropdown() {
    if (!_isDropdownOpen) return;

    _isDropdownOpen = false;
    _overlayEntry?.remove();
    _overlayEntry = null;
    _searchController.clear();
  }

  void _updateOverlay() {
    if (_overlayEntry != null) {
      _overlayEntry!.markNeedsBuild();
    }
  }

  // Helper method to build text with red "(Suspended)"
  Widget _buildDisplayText(String text, bool isSelected) {
    final suspendedPattern = RegExp(r'\(Suspended\)', caseSensitive: false);
    final match = suspendedPattern.firstMatch(text);

    if (match == null) {
      // No "(Suspended)" found, return normal text
      return Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          color: isSelected ? Theme.of(context).primaryColor : Colors.black87,
        ),
      );
    }

    // Split text around "(Suspended)"
    final beforeSuspended = text.substring(0, match.start);
    final suspended = text.substring(match.start, match.end);
    final afterSuspended = text.substring(match.end);

    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          color: isSelected ? Theme.of(context).primaryColor : Colors.black87,
        ),
        children: [
          TextSpan(text: beforeSuspended),
          TextSpan(
            text: suspended,
            style: const TextStyle(color: Colors.grey),
          ),
          TextSpan(text: afterSuspended),
        ],
      ),
    );
  }

  OverlayEntry _createOverlayEntry() {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.of(context).size.height;

    final spaceBelow = screenHeight - offset.dy - size.height;
    final spaceAbove = offset.dy;

    final shouldOpenUpwards = spaceBelow < 200 && spaceAbove > spaceBelow;
    final maxHeight = shouldOpenUpwards ? (spaceAbove - 20).clamp(100.0, 300.0) : (spaceBelow - 20).clamp(100.0, 300.0);

    return OverlayEntry(
      builder: (context) => Stack(
        children: [
          // Transparent barrier to detect taps outside dropdown
          Positioned.fill(
            child: GestureDetector(
              onTap: () {
                _hideDropdown();
                _focusNode.unfocus();
              },
              behavior: HitTestBehavior.translucent,
              child: Container(),
            ),
          ),
          Positioned(
            left: offset.dx,
            top: shouldOpenUpwards ? offset.dy - maxHeight - 8 : offset.dy + size.height + 4,
            width: size.width,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
                child: Container(
                  constraints: BoxConstraints(maxHeight: maxHeight),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Search field
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search...',
                            prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey[600]),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            isDense: true,
                          ),
                          style: const TextStyle(fontSize: 14),
                          onChanged: _filterItems,
                          autofocus: true,
                        ),
                      ),
                      // Divider
                      Divider(height: 1, color: Colors.grey[300]),
                      // Items list
                      Flexible(
                        child: _filteredItems.isEmpty
                            ? const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            'No items found',
                            style: TextStyle(color: Colors.grey, fontSize: 14),
                            textAlign: TextAlign.center,
                          ),
                        )
                            : ListView.builder(
                          shrinkWrap: true,
                          itemCount: _filteredItems.length,
                          padding: EdgeInsets.zero,
                          itemBuilder: (context, index) {
                            final item = _filteredItems[index];
                            final isSelected = widget.value == item;

                            return InkWell(
                              onTap: () {
                                widget.onChanged?.call(item);
                                _hideDropdown();
                                _focusNode.unfocus();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _buildDisplayText(
                                        widget.displayText(item),
                                        isSelected,
                                      ),
                                    ),
                                    if (isSelected) Icon(Icons.check, size: 18, color: Theme.of(context).primaryColor),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _hideDropdown();
    _controller.dispose();
    _searchController.dispose();
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Build the text for the text field with red "(Suspended)"
    final currentText = _controller.text;
    final suspendedPattern = RegExp(r'\(Suspended\)', caseSensitive: false);
    final match = suspendedPattern.firstMatch(currentText);

    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTapDown: (_) {
          if (_isDropdownOpen) {
            _hideDropdown();
          } else {
            _showDropdown();
          }
        },
        child: AbsorbPointer(
          child: match != null
              ? InputDecorator(
            decoration: InputDecoration(
              labelText: widget.labelText,
              labelStyle: TextStyle(color: Colors.grey.shade400, fontSize: 16),
              border: const OutlineInputBorder(),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              suffixIcon: Icon(_isDropdownOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: widget.enabled ? null : Colors.grey),
              hintText: widget.enabled ? '--select--' : null,
              enabled: widget.enabled,
            ),
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  color: widget.enabled ? Colors.black87 : Colors.grey,
                  fontSize: 16,
                ),
                children: [
                  TextSpan(text: currentText.substring(0, match.start)),
                  TextSpan(
                    text: currentText.substring(match.start, match.end),
                    style: const TextStyle(color: Colors.grey),
                  ),
                  TextSpan(text: currentText.substring(match.end)),
                ],
              ),
            ),
          )
              : TextFormField(
            controller: _controller,
            focusNode: _focusNode,
            enabled: widget.enabled,
            decoration: InputDecoration(
              labelText: widget.labelText,
              labelStyle: TextStyle(color: Colors.grey.shade400, fontSize: 16),
              border: const OutlineInputBorder(),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              suffixIcon: Icon(_isDropdownOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: widget.enabled ? null : Colors.grey),
              hintText: widget.enabled ? '--select--' : null,
            ),
            style: TextStyle(color: widget.enabled ? Colors.black87 : Colors.grey),
            validator: (value) => widget.validator?.call(widget.value),
          ),
        ),
      ),
    );
  }
}

class SimpleSearchableDropdown2<T> extends StatefulWidget {
  final String? labelText;
  final String? hintText;
  final T? value;
  final List<T> items;
  final ValueChanged<T?>? onChanged;
  final String? Function(T?)? validator;
  final String Function(T) displayText;
  final bool enabled;

  const SimpleSearchableDropdown2({
    super.key,
    this.labelText,
    this.hintText,
    required this.items,
    required this.displayText,
    this.value,
    this.onChanged,
    this.validator,
    this.enabled = true,
  });

  @override
  State<SimpleSearchableDropdown2<T>> createState() => _SimpleSearchableDropdownState2<T>();
}

class _SimpleSearchableDropdownState2<T> extends State<SimpleSearchableDropdown2<T>> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();

  OverlayEntry? _overlayEntry;
  bool _isDropdownOpen = false;
  List<T> _filteredItems = [];

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    _updateText();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(SimpleSearchableDropdown2<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _updateText();
    }
    if (oldWidget.items != widget.items) {
      _filteredItems = widget.items;
      if (_isDropdownOpen) {
        _updateOverlay();
      }
    }
  }

  void _updateText() {
    _controller.text = widget.value != null ? widget.displayText(widget.value as T) : '';
  }

  void _onFocusChanged() {
    if (!_focusNode.hasFocus && _isDropdownOpen) {
      _hideDropdown();
    }
  }

  void _filterItems(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredItems = widget.items;
      } else {
        _filteredItems = widget.items.where((item) {
          return widget.displayText(item).toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
    _updateOverlay();
  }

  void _showDropdown() {
    if (_isDropdownOpen || !widget.enabled) return;

    _searchController.clear();
    _filteredItems = widget.items;
    _isDropdownOpen = true;
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _hideDropdown() {
    if (!_isDropdownOpen) return;

    _isDropdownOpen = false;
    _overlayEntry?.remove();
    _overlayEntry = null;
    _searchController.clear();
  }

  void _updateOverlay() {
    if (_overlayEntry != null) {
      _overlayEntry!.markNeedsBuild();
    }
  }

  // Helper method to build text with red "(Suspended)"
  Widget _buildDisplayText(String text, bool isSelected) {
    final suspendedPattern = RegExp(r'\(Suspended\)', caseSensitive: false);
    final match = suspendedPattern.firstMatch(text);

    if (match == null) {
      // No "(Suspended)" found, return normal text
      return Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          color: isSelected ? Theme.of(context).primaryColor : Colors.black87,
        ),
      );
    }

    // Split text around "(Suspended)"
    final beforeSuspended = text.substring(0, match.start);
    final suspended = text.substring(match.start, match.end);
    final afterSuspended = text.substring(match.end);

    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          color: isSelected ? Theme.of(context).primaryColor : Colors.black87,
        ),
        children: [
          TextSpan(text: beforeSuspended),
          TextSpan(
            text: suspended,
            style: const TextStyle(color: Colors.grey),
          ),
          TextSpan(text: afterSuspended),
        ],
      ),
    );
  }

  OverlayEntry _createOverlayEntry() {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.of(context).size.height;

    final spaceBelow = screenHeight - offset.dy - size.height;
    final spaceAbove = offset.dy;

    final shouldOpenUpwards = spaceBelow < 200 && spaceAbove > spaceBelow;
    final maxHeight = shouldOpenUpwards ? (spaceAbove - 20).clamp(100.0, 300.0) : (spaceBelow - 20).clamp(100.0, 300.0);

    return OverlayEntry(
      builder: (context) => Stack(
        children: [
          // Transparent barrier to detect taps outside dropdown
          Positioned.fill(
            child: GestureDetector(
              onTap: () {
                _hideDropdown();
                _focusNode.unfocus();
              },
              behavior: HitTestBehavior.translucent,
              child: Container(),
            ),
          ),
          Positioned(
            left: offset.dx,
            top: shouldOpenUpwards ? offset.dy - maxHeight - 8 : offset.dy + size.height + 4,
            width: size.width,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              child: Material(
                elevation: 0,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  constraints: BoxConstraints(maxHeight: maxHeight),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Search field
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search...',
                            prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey[600]),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: const Color(0xFFE5E7EB)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: const Color(0xFFE5E7EB)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.primaryColor, width: 2),
                            ),
                            filled: true,
                            fillColor: AppColors.softGrey,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          ),
                          style: const TextStyle(fontSize: 14),
                          onChanged: _filterItems,
                          autofocus: true,
                        ),
                      ),
                      // Divider
                      Divider(height: 1, color: const Color(0xFFE5E7EB)),
                      // Items list
                      Flexible(
                        child: _filteredItems.isEmpty
                            ? const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            'No items found',
                            style: TextStyle(color: Colors.grey, fontSize: 14),
                            textAlign: TextAlign.center,
                          ),
                        )
                            : ListView.builder(
                          shrinkWrap: true,
                          itemCount: _filteredItems.length,
                          padding: EdgeInsets.zero,
                          itemBuilder: (context, index) {
                            final item = _filteredItems[index];
                            final isSelected = widget.value == item;

                            return InkWell(
                              onTap: () {
                                widget.onChanged?.call(item);
                                _hideDropdown();
                                _focusNode.unfocus();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _buildDisplayText(
                                        widget.displayText(item),
                                        isSelected,
                                      ),
                                    ),
                                    if (isSelected) Icon(Icons.check, size: 18, color: Theme.of(context).primaryColor),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _hideDropdown();
    _controller.dispose();
    _searchController.dispose();
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Build the text for the text field with red "(Suspended)"
    final currentText = _controller.text;
    final suspendedPattern = RegExp(r'\(Suspended\)', caseSensitive: false);
    final match = suspendedPattern.firstMatch(currentText);

    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTapDown: (_) {
          if (_isDropdownOpen) {
            _hideDropdown();
          } else {
            _showDropdown();
          }
        },
        child: AbsorbPointer(
          child: match != null
              ? InputDecorator(
            decoration: InputDecoration(
              labelText: widget.labelText,
              labelStyle: TextStyle(color: Colors.black87, fontSize: 16),
              hintText: widget.enabled ? '--select--' : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: const Color(0xFFE5E7EB)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: const Color(0xFFE5E7EB)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primaryColor, width: 2),
              ),
              filled: true,
              fillColor: AppColors.softGrey,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              enabled: widget.enabled,
              suffixIcon: Icon(
                _isDropdownOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: widget.enabled ? null : Colors.grey,
              ),
            ),
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  color: widget.enabled ? Colors.black87 : Colors.grey,
                  fontSize: 16,
                ),
                children: [
                  TextSpan(text: currentText.substring(0, match.start)),
                  TextSpan(
                    text: currentText.substring(match.start, match.end),
                    style: const TextStyle(color: Colors.grey),
                  ),
                  TextSpan(text: currentText.substring(match.end)),
                ],
              ),
            ),
          )
              : TextFormField(
            controller: _controller,
            focusNode: _focusNode,
            enabled: widget.enabled,
            decoration: InputDecoration(
              labelText: widget.labelText,
              labelStyle: TextStyle(color: Colors.black87, fontSize: 16),
              hintText: widget.enabled ? '--select--' : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: const Color(0xFFE5E7EB)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: const Color(0xFFE5E7EB)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primaryColor, width: 2),
              ),
              filled: true,
              fillColor: AppColors.softGrey,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              suffixIcon: Icon(
                _isDropdownOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: widget.enabled ? null : Colors.grey,
              ),
            ),
            style: TextStyle(color: widget.enabled ? Colors.black87 : Colors.grey),
            validator: (value) => widget.validator?.call(widget.value),
          ),
        ),
      ),
    );
  }
}