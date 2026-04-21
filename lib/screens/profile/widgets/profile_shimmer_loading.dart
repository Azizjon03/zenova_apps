import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Skeleton loading state for the profile page using shimmer effect.
///
/// This widget displays a loading skeleton that matches the structure
/// of the actual profile page for better user experience.
class ProfileShimmerLoading extends StatelessWidget {
  const ProfileShimmerLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile header shimmer
          _buildProfileHeaderShimmer(colorScheme),
          const SizedBox(height: 24),

          // Navigation items shimmer (4 items)
          ...List.generate(
            4,
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildNavigationItemShimmer(colorScheme),
            ),
          ),

          const SizedBox(height: 16),

          // User info card shimmer
          _buildUserInfoCardShimmer(colorScheme),

          const SizedBox(height: 12),

          // Language selector shimmer
          _buildNavigationItemShimmer(colorScheme),

          const SizedBox(height: 12),

          // Version info shimmer
          _buildNavigationItemShimmer(colorScheme),

          const SizedBox(height: 12),

          // Logout button shimmer
          _buildLogoutButtonShimmer(colorScheme),
        ],
      ),
    );
  }

  Widget _buildProfileHeaderShimmer(ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _shimmerBox(width: 200, height: 24, colorScheme: colorScheme),
              const SizedBox(height: 8),
              _shimmerBox(width: 150, height: 18, colorScheme: colorScheme),
            ],
          ),
        ),
        // Avatar shimmer
        Shimmer.fromColors(
          baseColor: colorScheme.surfaceContainerHighest,
          highlightColor: colorScheme.surface,
          child: CircleAvatar(
            radius: 30,
            backgroundColor: colorScheme.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationItemShimmer(ColorScheme colorScheme) {
    return Shimmer.fromColors(
      baseColor: colorScheme.surfaceContainerHighest,
      highlightColor: colorScheme.surface,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _buildUserInfoCardShimmer(ColorScheme colorScheme) {
    return Shimmer.fromColors(
      baseColor: colorScheme.surfaceContainerHighest,
      highlightColor: colorScheme.surface,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _shimmerBox(width: 180, height: 16, colorScheme: colorScheme),
            const SizedBox(height: 12),
            _shimmerBox(width: 200, height: 16, colorScheme: colorScheme),
            const SizedBox(height: 12),
            _shimmerBox(width: 220, height: 16, colorScheme: colorScheme),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButtonShimmer(ColorScheme colorScheme) {
    return Shimmer.fromColors(
      baseColor: colorScheme.surfaceContainerHighest,
      highlightColor: colorScheme.surface,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  Widget _shimmerBox({
    required double width,
    required double height,
    required ColorScheme colorScheme,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
