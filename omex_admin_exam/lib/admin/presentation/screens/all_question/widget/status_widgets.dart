import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ErrorStateWidget extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  final bool isTablet;

  const ErrorStateWidget({super.key, required this.error, required this.onRetry, required this.isTablet});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: isTablet ? 80 : 64, color: Colors.red),
          SizedBox(height: isTablet ? 24 : 16),
          Text('Something went wrong!', style: TextStyle(fontSize: isTablet ? 20 : 16, color: Colors.red, fontWeight: FontWeight.w600)),
          SizedBox(height: isTablet ? 12 : 8),
          Text('Please check your connection and try again', style: TextStyle(color: Colors.red.shade400, fontSize: isTablet ? 16 : 14)),
          SizedBox(height: isTablet ? 24 : 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: Icon(Icons.refresh, color: Colors.white, size: isTablet ? 20 : 16),
            label: Text('Retry', style: TextStyle(fontSize: isTablet ? 16 : 14, color: Colors.white, fontWeight: FontWeight.w600)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, padding: EdgeInsets.symmetric(horizontal: isTablet ? 24 : 16, vertical: isTablet ? 16 : 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          ),
        ],
      ),
    );
  }
}

class EmptyStateWidget extends StatelessWidget {
  final bool isTablet;
  const EmptyStateWidget({super.key, required this.isTablet});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.quiz_outlined, size: isTablet ? 80 : 64, color: Colors.red.shade300),
          SizedBox(height: isTablet ? 24 : 16),
          Text('No questions found!', style: TextStyle(fontSize: isTablet ? 20 : 16, color: Colors.red.shade600, fontWeight: FontWeight.w600)),
          SizedBox(height: isTablet ? 12 : 8),
          Text('Try adjusting your filters or search terms', style: TextStyle(color: Colors.red.shade400, fontSize: isTablet ? 16 : 14)),
        ],
      ),
    );
  }
}

class ShimmerLoadingList extends StatelessWidget {
  final bool isTablet;
  const ShimmerLoadingList({super.key, required this.isTablet});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: EdgeInsets.only(bottom: isTablet ? 20 : 10),
        itemCount: 6,
        itemBuilder: (context, index) => Padding(
          padding: EdgeInsets.only(bottom: isTablet ? 16 : 12),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding: EdgeInsets.all(isTablet ? 16 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: double.infinity, height: 20, color: Colors.white),
                  SizedBox(height: isTablet ? 16 : 12),
                  Row(children: [Container(width: 100, height: 16, color: Colors.white), const SizedBox(width: 16), Container(width: 80, height: 16, color: Colors.white)]),
                  SizedBox(height: isTablet ? 16 : 12),
                  Container(width: 120, height: 16, color: Colors.white),
                  SizedBox(height: isTablet ? 16 : 12),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    Container(width: 80, height: 36, margin: const EdgeInsets.only(left: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
                    Container(width: 80, height: 36, margin: const EdgeInsets.only(left: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}