import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/features/onboarding/presentation/components/splash_screen.dart';

/// Review screen for the splash variants: swipe or tap a chip to compare
/// A (egg-top dome), B (semicircle dome) and C (pointed dome).
/// Not part of the normal app flow.
class SplashPreviewScreen extends StatefulWidget {
  const SplashPreviewScreen({super.key, this.initialVariant = SplashVariant.night});

  final SplashVariant initialVariant;

  @override
  State<SplashPreviewScreen> createState() => _SplashPreviewScreenState();
}

class _SplashPreviewScreenState extends State<SplashPreviewScreen> {
  late final PageController _controller = PageController(initialPage: widget.initialVariant.index);
  late SplashVariant _variant = widget.initialVariant;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(SplashVariant variant) {
    setState(() => _variant = variant);
    _controller.animateToPage(
      variant.index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _controller,
            onPageChanged: (index) => setState(() => _variant = SplashVariant.values[index]),
            children: [
              for (final variant in SplashVariant.values)
                SplashScreen(key: ValueKey(variant), variant: variant),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 18,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _variant.domeLabel,
                  style: TextStyle(
                    color: _variant == SplashVariant.light
                        ? const Color(0xFF10363E)
                        : const Color(0xFFF0DEB2),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final variant in SplashVariant.values) ...[
                      if (variant != SplashVariant.values.first) const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(variant.label),
                        selected: _variant == variant,
                        showCheckmark: false,
                        onSelected: (_) => _select(variant),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
