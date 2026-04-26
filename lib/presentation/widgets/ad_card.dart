import 'package:flutter/material.dart';

class AdCard extends StatelessWidget {
  final String imageUrl;
  final VoidCallback? onTap;

  const AdCard({
    super.key,
    required this.imageUrl,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: const Color(0xFFFFEBEA),
              child: const Center(
                child: Icon(Icons.ads_click, color: Color(0xFFFF3B30), size: 40),
              ),
            ),
          ),
        ),
      ),
    );
  }
}