import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerSpecialEventCard extends StatelessWidget {
  const ShimmerSpecialEventCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _shimmerBox(width: 200, height: 16),
            const SizedBox(height: 8),
            _shimmerRow(),
            _shimmerRow(),
            _shimmerRow(),
            _shimmerRow(),
            _shimmerRow(),
            const SizedBox(height: 8),
            _shimmerBox(width: 100, height: 16),
            _shimmerBox(width: 150, height: 16),
          ],
        ),
      ),
    );
  }

  Widget _shimmerBox({required double width, required double height}) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  Widget _shimmerRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _shimmerBox(width: 150, height: 12),
          _shimmerBox(width: 80, height: 12),
        ],
      ),
    );
  }
}
