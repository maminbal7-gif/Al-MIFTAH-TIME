import 'package:flutter/material.dart';

class LiveTickerBar extends StatefulWidget {
  final String text;
  const LiveTickerBar({super.key, required this.text});

  @override
  State<LiveTickerBar> createState() => _LiveTickerBarState();
}

class _LiveTickerBarState extends State<LiveTickerBar> {
  final ScrollController _controller = ScrollController();
  bool _running = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loopScroll());
  }

  Future<void> _loopScroll() async {
    while (mounted && _running) {
      await Future.delayed(const Duration(milliseconds: 60));
      if (!_controller.hasClients) continue;
      final max = _controller.position.maxScrollExtent;
      if (max <= 0) continue;
      final next = _controller.offset + 2.2;
      if (next >= max) {
        _controller.jumpTo(0);
      } else {
        _controller.jumpTo(next);
      }
    }
  }

  @override
  void dispose() {
    _running = false;
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      width: double.infinity,
      color: const Color(0xFF0C3B2E),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          const Icon(Icons.sensors, size: 16, color: Color(0xFFF5D061)),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Text(
                '${widget.text}    •    ${widget.text}    •    ',
                maxLines: 1,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
