import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/core/extensions/extension_object.dart';

class AnimatedZikrProgressCounter extends StatelessWidget {
  final int currentIndex;
  final int totalCount;

  const AnimatedZikrProgressCounter({
    super.key,
    required this.currentIndex,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      "${(currentIndex + 1).toArabicNumber()} : ${totalCount.toArabicNumber()}",
      key: ValueKey<int>(currentIndex),
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
