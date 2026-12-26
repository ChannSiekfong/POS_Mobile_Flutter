import 'package:material_ui/material_ui.dart';

class ProductBadge extends StatelessWidget {
  final String name;
  final double size;
  final double fontSize;
  final double radius;

  const ProductBadge({
    super.key,
    required this.name,
    this.size = 36,
    this.fontSize = 15,
    this.radius = 8,
  });

  Color _backgroundColor() {
    final lower = name.toLowerCase();
    if (lower.contains('water') || lower.contains('milk')) {
      return const Color(0xFFE8F2FF);
    }
    if (lower.contains('cola') || lower.contains('coffee')) {
      return const Color(0xFFFCEDEE);
    }
    if (lower.contains('juice')) {
      return const Color(0xFFFFF0E3);
    }
    return const Color(0xFFFFF3DC);
  }

  Color _textColor() {
    final lower = name.toLowerCase();
    if (lower.contains('water') || lower.contains('milk')) {
      return const Color(0xFF32669E);
    }
    if (lower.contains('cola') || lower.contains('coffee')) {
      return const Color(0xFFA65059);
    }
    if (lower.contains('juice')) {
      return const Color(0xFFA96B32);
    }
    return const Color(0xFF9A6B24);
  }

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _backgroundColor(),
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: _textColor(),
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
