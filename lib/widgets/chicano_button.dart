import 'package:flutter/material.dart';
import '../theme/chicano_theme.dart';

// Botón estilo Chicano (rectangular, nítido, con bordes)
class ChicanoButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? textColor;
  final IconData? icon;
  final double? width;
  final double? height;
  final bool isAccent;
  final bool isDanger;
  final TextStyle? textStyle;

  const ChicanoButton({
    super.key,
    required this.text,
    this.onPressed,
    this.backgroundColor,
    this.borderColor,
    this.textColor,
    this.icon,
    this.width,
    this.height,
    this.isAccent = false,
    this.isDanger = false,
    this.textStyle,
  });

  @override
  State<ChicanoButton> createState() => _ChicanoButtonState();
}

class _ChicanoButtonState extends State<ChicanoButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    _controller.reverse();
  }

  void _handleTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isDanger
        ? ChicanoColors.darkRed
        : widget.isAccent
            ? ChicanoColors.gold
            : widget.backgroundColor ?? ChicanoColors.surBlue;

    final borderColor = widget.isDanger
        ? ChicanoColors.bloodRed
        : widget.isAccent
            ? ChicanoColors.darkGold
            : widget.borderColor ?? ChicanoColors.pureWhite;

    final textColor = widget.textColor ??
        (widget.isAccent ? ChicanoColors.pureBlack : ChicanoColors.pureWhite);

    return GestureDetector(
      onTapDown: widget.onPressed != null ? _handleTapDown : null,
      onTapUp: widget.onPressed != null ? _handleTapUp : null,
      onTapCancel: widget.onPressed != null ? _handleTapCancel : null,
      onTap: widget.onPressed,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final scale = 1.0 - (_controller.value * 0.05);
          final offset = _controller.value * 2.0;

          return Transform.scale(
            scale: scale,
            child: Transform.translate(
              offset: Offset(offset, offset),
              child: Container(
                width: widget.width,
                height: widget.height ?? 50,
                decoration: BoxDecoration(
                  color: bgColor,
                  border: Border.all(
                    color: borderColor,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: ChicanoColors.pureBlack.withValues(alpha: 0.6),
                      offset: Offset(4 - offset, 4 - offset),
                      blurRadius: 0,
                    ),
                    BoxShadow(
                      color: bgColor.withValues(alpha: 0.3),
                      offset: const Offset(0, 0),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          color: textColor,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.text.toUpperCase(),
                        style: widget.textStyle ??
                            ChicanoTextStyles.impactLabel.copyWith(
                              color: textColor,
                              fontSize: 16,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Botón de icono estilo Chicano
class ChicanoIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? iconColor;
  final double size;
  final String? tooltip;

  const ChicanoIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.backgroundColor,
    this.iconColor,
    this.size = 48,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final button = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? ChicanoColors.uiPanel,
        border: Border.all(
          color: ChicanoColors.pureWhite,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: ChicanoColors.pureBlack.withValues(alpha: 0.5),
            offset: const Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(
          icon,
          color: iconColor ?? ChicanoColors.pureWhite,
          size: size * 0.5,
        ),
        onPressed: onPressed,
        padding: EdgeInsets.zero,
      ),
    );

    if (tooltip != null) {
      return Tooltip(
        message: tooltip,
        child: button,
      );
    }

    return button;
  }
}

// Botón de carrito estilo Chicano (especial para el pase de batalla)
class ChicanoCartButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final int? notificationCount;

  const ChicanoCartButton({
    super.key,
    this.onPressed,
    this.notificationCount,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: ChicanoColors.gold.withValues(alpha: 0.3),
            border: Border.all(
              color: ChicanoColors.gold,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: ChicanoColors.pureBlack.withValues(alpha: 0.5),
                offset: const Offset(4, 4),
                blurRadius: 0,
              ),
              BoxShadow(
                color: ChicanoColors.gold.withValues(alpha: 0.5),
                offset: const Offset(0, 0),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(
              Icons.shopping_cart,
              color: ChicanoColors.gold,
              size: 28,
            ),
            onPressed: onPressed,
          ),
        ),
        if (notificationCount != null && notificationCount! > 0)
          Positioned(
            top: -4,
            right: -4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: ChicanoColors.darkRed,
                shape: BoxShape.circle,
                border: Border.all(
                  color: ChicanoColors.pureWhite,
                  width: 2,
                ),
              ),
              constraints: const BoxConstraints(
                minWidth: 20,
                minHeight: 20,
              ),
              child: Center(
                child: Text(
                  notificationCount.toString(),
                  style: const TextStyle(
                    color: ChicanoColors.pureWhite,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

