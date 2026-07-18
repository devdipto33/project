import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

class SearchBarWidget extends StatelessWidget {
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onFilterTap;

  const SearchBarWidget({
    super.key,
    this.hintText = 'Search tasks...',
    required this.onChanged,
    this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 14),
            Icon(
              Icons.search_rounded,
              color: isDark ? Colors.grey[500] : Colors.grey[400],
              size: 22,
            ),
            Expanded(
              child: TextField(
                onChanged: onChanged,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: isDark ? Colors.white : const Color(0xFF2D3142),
                ),
                decoration: InputDecoration(
                  hintText: hintText,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  hintStyle: GoogleFonts.poppins(
                    color: isDark ? Colors.grey[500] : Colors.grey[400],
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            if (onFilterTap != null)
              IconButton(
                onPressed: onFilterTap,
                icon: Icon(
                  Icons.tune_rounded,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  size: 22,
                ),
              ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 350.ms);
  }
}
