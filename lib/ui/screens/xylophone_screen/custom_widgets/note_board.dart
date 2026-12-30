import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Marca su contenido como una nota que [NoteBoard] puede detectar.
class NoteTarget extends StatelessWidget {
  const NoteTarget({super.key, required this.sound, required this.child});

  final int sound;
  final Widget child;

  @override
  Widget build(BuildContext context) => MetaData(
        metaData: this,
        behavior: HitTestBehavior.opaque,
        child: child,
      );
}

/// Sigue cada dedo por separado y avisa cuando entra en una nota, tanto al
/// tocarla como al llegar a ella arrastrando.
class NoteBoard extends StatefulWidget {
  const NoteBoard({super.key, required this.onNote, required this.child});

  /// [dragged] es true si el dedo llegó a la nota deslizándose.
  final void Function(int sound, Offset globalPosition, {required bool dragged})
      onNote;
  final Widget child;

  @override
  State<NoteBoard> createState() => _NoteBoardState();
}

class _NoteBoardState extends State<NoteBoard> {
  /// Distancia entre comprobaciones, para no saltarse notas al deslizar rápido.
  static const double _step = 8;

  final Map<int, ({Offset position, int? sound})> _pointers = {};

  int? _soundAt(Offset globalPosition) {
    final box = context.findRenderObject()! as RenderBox;
    final result = BoxHitTestResult();
    box.hitTest(result, position: box.globalToLocal(globalPosition));
    for (final entry in result.path) {
      if (entry.target case RenderMetaData(metaData: final NoteTarget target)) {
        return target.sound;
      }
    }
    return null;
  }

  void _moveTo(int pointer, Offset position, {required bool dragged}) {
    final sound = _soundAt(position);
    final previous = _pointers[pointer]?.sound;
    _pointers[pointer] = (position: position, sound: sound);
    if (sound != null && sound != previous) {
      widget.onNote(sound, position, dragged: dragged);
    }
  }

  void _onPointerMove(PointerMoveEvent event) {
    final start = _pointers[event.pointer]?.position;
    if (start == null) return;
    final delta = event.position - start;
    final steps = (delta.distance / _step).ceil();
    for (int i = 1; i <= steps; i++) {
      _moveTo(event.pointer, start + delta * (i / steps), dragged: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) =>
          _moveTo(event.pointer, event.position, dragged: false),
      onPointerMove: _onPointerMove,
      onPointerUp: (event) => _pointers.remove(event.pointer),
      onPointerCancel: (event) => _pointers.remove(event.pointer),
      child: widget.child,
    );
  }
}
