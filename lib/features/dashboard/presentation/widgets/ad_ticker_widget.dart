import 'package:flutter/material.dart';
import '../../../../common/app_colors.dart';
import '../../../../core/components/glass_container.dart';

class AdTickerWidget extends StatefulWidget {
  final List<String> ads;

  const AdTickerWidget({
    super.key,
    required this.ads,
  });

  @override
  State<AdTickerWidget> createState() => _AdTickerWidgetState();
}

class _AdTickerWidgetState extends State<AdTickerWidget> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    
    // Start animation after widget is fully laid out
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _animateScroll();
    });
  }

  void _animateScroll() async {
    if (!mounted || !_scrollController.hasClients) return;

    double maxScroll = _scrollController.position.maxScrollExtent;
    double currentScroll = _scrollController.offset;
    double distanceRemaining = maxScroll - currentScroll;

    // Speed: 40 pixels per second
    double speed = 40.0; 
    int durationMs = ((distanceRemaining / speed) * 1000).toInt();

    if (durationMs <= 0) {
      _scrollController.jumpTo(0);
      // Wait briefly before starting next loop
      await Future.delayed(const Duration(milliseconds: 200));
      _animateScroll();
      return;
    }

    _scrollController.animateTo(
      maxScroll,
      duration: Duration(milliseconds: durationMs),
      curve: Curves.linear,
    ).then((completed) {
      if (mounted) {
        _scrollController.jumpTo(0);
        _animateScroll();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext buildContext) {
    // Join ads with separator
    final String fullText = widget.ads.join("   •   ");
    
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      borderRadius: 12,
      borderColor: AppColors.glassBorder,
      child: Row(
        children: [
          // Ad label badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.accent],
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              "ANNOUNCEMENT",
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 1.0,
              ),
            ),
          ),
          const SizedBox(width: 16),
          
          // Scrolling Text viewport
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(), // Scroll only via code
              child: Row(
                children: [
                  // First occurrence of text
                  Text(
                    fullText,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimaryDark,
                    ),
                  ),
                  // Extra blank space at the end to make loop smooth
                  SizedBox(width: MediaQuery.of(buildContext).size.width),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
