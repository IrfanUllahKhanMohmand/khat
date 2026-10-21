import 'package:flutter/material.dart';

import '../../domain/entities/pashto_letter.dart';

class TracePage extends StatefulWidget {
  const TracePage({super.key, required this.letter});

  final PashtoLetter letter;

  @override
  State<TracePage> createState() => _TracePageState();
}

class _TracePageState extends State<TracePage> {
  final List<List<Offset>> _strokes = [];
  List<Offset> _activeStroke = [];

  bool get _hasTrace => _strokes.any((stroke) => stroke.length >= 4);

  void _startStroke(Offset point) {
    setState(() {
      _activeStroke = [point];
    });
  }

  void _extendStroke(Offset point) {
    if (_activeStroke.isEmpty) {
      return;
    }
    setState(() {
      _activeStroke = [..._activeStroke, point];
    });
  }

  void _endStroke() {
    if (_activeStroke.length < 2) {
      setState(() {
        _activeStroke = [];
      });
      return;
    }
    setState(() {
      _strokes.add(_activeStroke);
      _activeStroke = [];
    });
  }

  void _clear() {
    setState(() {
      _strokes.clear();
      _activeStroke = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.letter.pashtoName),
        actions: [
          IconButton(
            tooltip: 'Clear',
            onPressed: _strokes.isEmpty && _activeStroke.isEmpty ? null : _clear,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Trace ${widget.letter.latin}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              _hasTrace
                  ? 'Nice work — keep following the shape.'
                  : 'Draw over the letter with your finger.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: GestureDetector(
                    onPanStart: (details) => _startStroke(details.localPosition),
                    onPanUpdate: (details) =>
                        _extendStroke(details.localPosition),
                    onPanEnd: (_) => _endStroke(),
                    child: CustomPaint(
                      painter: _TracePainter(
                        glyph: widget.letter.glyph,
                        strokes: _strokes,
                        activeStroke: _activeStroke,
                        strokeColor: colorScheme.primary,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
            if (_hasTrace) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Mark as practised'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TracePainter extends CustomPainter {
  _TracePainter({
    required this.glyph,
    required this.strokes,
    required this.activeStroke,
    required this.strokeColor,
  });

  final String glyph;
  final List<List<Offset>> strokes;
  final List<Offset> activeStroke;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: glyph,
        style: TextStyle(
          fontSize: size.shortestSide * 0.55,
          color: const Color(0x33000000),
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        (size.width - textPainter.width) / 2,
        (size.height - textPainter.height) / 2,
      ),
    );

    final paint = Paint()
      ..color = strokeColor
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final stroke in [...strokes, activeStroke]) {
      if (stroke.length < 2) {
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final point in stroke.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TracePainter oldDelegate) {
    return oldDelegate.glyph != glyph ||
        oldDelegate.strokes != strokes ||
        oldDelegate.activeStroke != activeStroke ||
        oldDelegate.strokeColor != strokeColor;
  }
}
