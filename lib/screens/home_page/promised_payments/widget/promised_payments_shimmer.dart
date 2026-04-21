import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class PromisedPaymentsShimmer extends StatelessWidget {
  const PromisedPaymentsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 5,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Shimmer.fromColors(
                        baseColor: Colors.grey[300]!,
                        highlightColor: Colors.grey[100]!,
                        child: Container(
                          width: 160,
                          height: 20,
                          color: Colors.grey[300],
                        ),
                      ),
                      Shimmer.fromColors(
                        baseColor: Colors.grey[300]!,
                        highlightColor: Colors.grey[100]!,
                        child: Container(
                          width: 30,
                          height: 20,
                          color: Colors.grey[300],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildShimmerRow("Сумма договора:", 100),
                  const SizedBox(height: 8),
                  _buildShimmerRow("Платеж:", 120),
                  const SizedBox(height: 8),
                  _buildShimmerRow("Дата обещанного платежа:", 80),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildShimmerRow(String label, double valueWidth) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[700])),
        Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            width: valueWidth,
            height: 16,
            color: Colors.grey[300],
          ),
        ),
      ],
    );
  }
}
