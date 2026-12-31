import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:xylophone/core/constants/notes_constants.dart';
import 'package:xylophone/core/models/note_data.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/bars_entrance.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/note_button.dart';

/// Barras del xilófono, con la más grave abajo.
///
/// Todas están montadas siempre y las que no caben en [range] quedan por encima
/// del borde. Así, cambiar de rango solo mueve barras que ya existen: no hay
/// que crear ni destruir ninguna mientras dura la transición.
class NoteBars extends StatefulWidget {
  const NoteBars({super.key, required this.range, required this.notes});

  final NoteRange range;

  /// Todas las notas, de la más aguda a la más grave.
  final List<NoteData> notes;

  @override
  State<NoteBars> createState() => _NoteBarsState();
}

class _NoteBarsState extends State<NoteBars> with TickerProviderStateMixin {
  static const Duration _rangeDuration = Duration(milliseconds: 450);

  late final BarsEntrance _entrance =
      BarsEntrance(vsync: this, count: widget.range.count);

  /// Cuántas barras caben en pantalla. Durante la transición es fraccionario.
  late final AnimationController _count = AnimationController(
    vsync: this,
    lowerBound: NoteRange.values.first.count.toDouble(),
    upperBound: NoteRange.values.last.count.toDouble(),
    value: widget.range.count.toDouble(),
  )..addStatusListener(_onCountStatus);

  bool _isChanging = false;

  /// Nota más aguda que se ve, contando las que entran o salen.
  late int _highestVisible = widget.range.count;

  /// Se guardan para que cambiar de rango no reconstruya los botones.
  late List<NoteButton> _buttons = _buildButtons();

  List<NoteButton> _buildButtons() => [
        for (final note in widget.notes)
          NoteButton(
            name: note.name,
            sound: note.sound,
            color: note.color,
            entrance: _entrance,
          ),
      ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Al terminar deja de hacer falta el recorte.
      _entrance.start().whenComplete(() => setState(() {}));
    });
  }

  @override
  void didUpdateWidget(NoteBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.notes, widget.notes)) _buttons = _buildButtons();
    if (oldWidget.range == widget.range) return;
    final target = widget.range.count.toDouble();
    if (!_entrance.isCompleted) {
      // El rango guardado llega justo al abrir la app: no es un cambio.
      _entrance.count = widget.range.count;
      _count.value = target;
      _highestVisible = widget.range.count;
      return;
    }
    _isChanging = true;
    _highestVisible = math.max(widget.range.count, _count.value.ceil());
    _count.animateTo(
      target,
      duration: _rangeDuration,
      curve: Curves.easeInOutCubic,
    );
  }

  void _onCountStatus(AnimationStatus status) {
    if (status.isCompleted && _isChanging) {
      setState(() {
        _isChanging = false;
        _highestVisible = widget.range.count;
      });
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    _count.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      // Solo hace falta mientras las barras salen del lateral o cruzan el borde
      // superior.
      clipBehavior: _isChanging || !_entrance.isCompleted
          ? Clip.hardEdge
          : Clip.none,
      clipper: const _BarsClipper(),
      child: CustomMultiChildLayout(
        delegate: _BarsLayout(
          count: _count,
          screenWidth: MediaQuery.sizeOf(context).width,
        ),
        children: [
          for (final button in _buttons)
            LayoutId(
              key: ValueKey(button.sound),
              id: button.sound,
              child: Offstage(
                offstage: button.sound > _highestVisible,
                // Una nota que está saliendo ya no se puede tocar.
                child: IgnorePointer(
                  ignoring: button.sound > widget.range.count,
                  child: button,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Deja sitio a la derecha: al entrar, las barras se pasan un poco de largo.
class _BarsClipper extends CustomClipper<Rect> {
  const _BarsClipper();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, 0, size.width * 1.1, size.height);

  @override
  bool shouldReclip(_BarsClipper oldClipper) => false;
}

/// Coloca las barras según [count]. Al animarlo solo se repite el layout, sin
/// reconstruir los widgets.
class _BarsLayout extends MultiChildLayoutDelegate {
  _BarsLayout({required this.count, required this.screenWidth})
      : super(relayout: count);

  /// Parte de la pantalla que separa la barra más corta de la más larga.
  static const double _taper = 0.55;

  /// Tamaño fijo de las barras que quedan fuera, para no repetir su layout.
  static const Size _hiddenSize = Size(120, 40);

  final Animation<double> count;
  final double screenWidth;

  /// Con 13 notas las barras son más bajas y necesitan el espacio.
  double get _gap {
    final small = NoteRange.eight.count;
    final t = (count.value - small) / (NoteRange.thirteen.count - small);
    return lerpDouble(10, 5, t.clamp(0, 1))!;
  }

  @override
  void performLayout(Size size) {
    final slot = size.height / count.value;
    for (int sound = 1; hasChild(sound); sound++) {
      final isHidden = sound - 1 >= count.value;
      final inset = screenWidth * _taper * (sound - 1) / count.value;
      layoutChild(
        sound,
        BoxConstraints.tight(isHidden
            ? _hiddenSize
            : Size(size.width - inset, math.max(0, slot - _gap))),
      );
      positionChild(sound, Offset(0, size.height - slot * sound));
    }
  }

  @override
  bool shouldRelayout(_BarsLayout oldDelegate) =>
      oldDelegate.count != count || oldDelegate.screenWidth != screenWidth;
}
