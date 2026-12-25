import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

/// 通用播放按钮（assets 音频）
class PlayButton extends StatefulWidget {
  final String asset;
  final String label;
  final bool dark;
  final double size;
  const PlayButton({
    super.key,
    required this.asset,
    this.label = '',
    this.dark = false,
    this.size = 18,
  });

  @override
  State<PlayButton> createState() => _PlayButtonState();
}

class _PlayButtonState extends State<PlayButton> {
  final AudioPlayer player = AudioPlayer();
  bool playing = false;

  @override
  void initState() {
    super.initState();
    player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => playing = false);
    });
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (playing) {
      await player.stop();
      if (mounted) setState(() => playing = false);
      return;
    }
    try {
      await player.play(AssetSource(widget.asset));
      if (mounted) setState(() => playing = true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('这条还没有语音'), duration: Duration(seconds: 1)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fg = widget.dark ? Colors.white : const Color(0xFF3A5A6E);
    return InkWell(
      onTap: _toggle,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(playing ? Icons.stop : Icons.play_circle_fill, size: widget.size, color: fg),
            if (widget.label.isNotEmpty) ...[
              const SizedBox(width: 4),
              Text(widget.label, style: TextStyle(fontSize: 12, color: fg)),
            ],
          ],
        ),
      ),
    );
  }
}
