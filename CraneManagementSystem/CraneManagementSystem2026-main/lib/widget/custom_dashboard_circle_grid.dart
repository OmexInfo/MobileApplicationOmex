import 'package:flutter/material.dart';

class MultipleCircleCardGrid extends StatelessWidget {
  final List<int> counts;
  final List<String> names;
  final List<bool>? visibilityList; // List to control card visibility
  final Function(int)? onCardPressed;

  const MultipleCircleCardGrid({
    Key? key,
    required this.counts,
    required this.names,
    this.visibilityList,
    this.onCardPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Define a list of dynamic background colors for circle avatars
    final List<Color> circleAvatarColors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.red,
      Colors.amber,
    ];

    return Expanded(
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisExtent: 225,
          // Increase the height to accommodate circle avatar and text
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: visibilityList?.where((isVisible) => isVisible).length ?? 0,
        itemBuilder: (context, index) {
          // Get the index of the visible card in the original list
          final visibleIndex = _getVisibleIndex(index);

          // Get the dynamic background color based on the visible index
          final Color backgroundColor =
              circleAvatarColors[visibleIndex % circleAvatarColors.length];

          return InkWell(
            onTap: () {
              if (onCardPressed != null) {
                onCardPressed!(
                    visibleIndex); // Pass the index of the tapped card
              }
            },
            child: Card(
              //color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(5), // Adjust padding here
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      backgroundColor: backgroundColor,
                      // Use dynamic background color
                      radius: 50,
                      child: Text(
                        counts[visibleIndex].toString(),
                        style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      names[visibleIndex],
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Function to get the index of the visible card in the original list
  int _getVisibleIndex(int visibleIndex) {
    int count = -1;
    for (int i = 0; i < visibilityList!.length; i++) {
      if (visibilityList![i]) {
        count++;
      }
      if (count == visibleIndex) {
        return i;
      }
    }
    return -1;
  }
}
