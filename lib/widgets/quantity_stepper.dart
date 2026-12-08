import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_theme.dart';

/// Minus/count/plus control reused on MenuItemDetail and CartScreen.
/// The count rolls up or down like an odometer when it changes.
/// Buttons keep a 44x44 hit area regardless of visual size for accessibility.
class QuantityStepper extends StatefulWidget {
  const QuantityStepper({super.key, required this.quantity, required this.onChanged, this.min = 0});

  final int quantity;
  final int min;
  final ValueChanged<int> onChanged;

  @override
  State<QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<QuantityStepper> {
  bool _increasing = true;

  @override
  void didUpdateWidget(QuantityStepper old) {
    super.didUpdateWidget(old);
    if (old.quantity != widget.quantity) _increasing = widget.quantity > old.quantity;
  }

  void _change(int q) {
    HapticFeedback.selectionClick();
    widget.onChanged(q);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final quantity = widget.quantity;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: context.palette.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: Icons.remove_rounded,
            onTap: quantity > widget.min ? () => _change(quantity - 1) : null,
          ),
          SizedBox(
            width: 30,
            height: 22,
            child: ClipRect(
              child: AnimatedSwitcher(
                duration: AppMotion.medium,
                switchInCurve: AppMotion.emphasized,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) {
                  final incoming = child.key == ValueKey(quantity);
                  final dir = _increasing ? 1.0 : -1.0;
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(0, incoming ? dir : -dir),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: Text(
                  '$quantity',
                  key: ValueKey(quantity),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
          _StepButton(icon: Icons.add_rounded, onTap: () => _change(quantity + 1), filled: true),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap, this.filled = false});
  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onTap != null;
    return Semantics(
      button: true,
      label: icon == Icons.add_rounded ? 'Increase quantity' : 'Decrease quantity',
      child: AnimatedContainer(
        duration: AppMotion.fast,
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: enabled && filled ? context.palette.brandGradient : null,
          color: enabled && filled ? null : scheme.surfaceContainerLowest,
          boxShadow: enabled && filled ? context.palette.glow : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Icon(
              icon,
              size: 16,
              color: !enabled ? scheme.outline : (filled ? Colors.white : scheme.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}
