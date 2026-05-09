import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../models/message_model.dart';
import '../core/theme.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isSentByMe;
  final bool showTime;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isSentByMe,
    this.showTime = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: 2, bottom: 2,
        left: isSentByMe ? 60 : 16,
        right: isSentByMe ? 16 : 60,
      ),
      child: Column(
        crossAxisAlignment:
            isSentByMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (showTime)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.bgElevated,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    DateFormat('h:mm a').format(message.createdAt),
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 10),
                  ),
                ),
              ),
            ),
          Container(
            padding: message.isImage
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: isSentByMe && !message.isImage ? AppTheme.messageSentGradient : null,
              color: isSentByMe ? null : AppTheme.bgElevated,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(isSentByMe ? 18 : 4),
                bottomRight: Radius.circular(isSentByMe ? 4 : 18),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 6, offset: const Offset(0, 2)),
              ],
            ),
            child: _buildContent(),
          ),
          const SizedBox(height: 2),
          if (isSentByMe)
            Icon(
              message.isRead ? Icons.done_all : Icons.done,
              size: 14,
              color: message.isRead ? AppTheme.accent : AppTheme.textMuted,
            ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (message.isImage) return _buildImageContent();
    if (message.isAudio) return _AudioPlayerWidget(url: message.mediaUrl ?? '');
    if (message.isFile) return _buildFileContent();
    return _buildTextContent();
  }

  Widget _buildTextContent() => Text(
    message.content,
    style: TextStyle(
      color: isSentByMe ? Colors.white : AppTheme.textPrimary,
      fontSize: 15, height: 1.4,
    ),
  );

  Widget _buildImageContent() => ClipRRect(
    borderRadius: BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(isSentByMe ? 18 : 4),
      bottomRight: Radius.circular(isSentByMe ? 4 : 18),
    ),
    child: CachedNetworkImage(
      imageUrl: message.mediaUrl ?? '',
      width: 220, height: 200, fit: BoxFit.cover,
      errorWidget: (_, __, ___) => const Icon(Icons.broken_image, color: AppTheme.textMuted, size: 48),
    ),
  );

  Widget _buildFileContent() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 42, height: 42,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(_getFileIcon(message.fileName ?? ''),
            color: isSentByMe ? Colors.white : AppTheme.primaryLight, size: 22),
      ),
      const SizedBox(width: 10),
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.fileName ?? message.content,
              style: TextStyle(
                color: isSentByMe ? Colors.white : AppTheme.textPrimary,
                fontSize: 13, fontWeight: FontWeight.w500),
              maxLines: 1, overflow: TextOverflow.ellipsis,
            ),
            if (message.fileSize != null)
              Text(
                message.fileSizeFormatted,
                style: TextStyle(
                  color: isSentByMe ? Colors.white70 : AppTheme.textMuted,
                  fontSize: 11),
              ),
          ],
        ),
      ),
    ],
  );

  IconData _getFileIcon(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    if (['pdf'].contains(ext)) return Icons.picture_as_pdf_rounded;
    if (['doc', 'docx'].contains(ext)) return Icons.description_rounded;
    if (['xls', 'xlsx'].contains(ext)) return Icons.table_chart_rounded;
    if (['mp4', 'mov', 'avi'].contains(ext)) return Icons.video_file_rounded;
    if (['mp3', 'wav', 'ogg'].contains(ext)) return Icons.audio_file_rounded;
    return Icons.insert_drive_file_rounded;
  }
}

// ===== مشغّل الصوت =====
class _AudioPlayerWidget extends StatefulWidget {
  final String url;
  const _AudioPlayerWidget({required this.url});

  @override
  State<_AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<_AudioPlayerWidget> {
  late final AudioPlayer _player;
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    if (widget.url.isNotEmpty) {
      _player.setUrl(widget.url).catchError((_) => Duration.zero);
    }
    _player.durationStream.listen((d) {
      if (mounted && d != null) setState(() => _duration = d);
    });
    _player.positionStream.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _player.playerStateStream.listen((s) {
      if (mounted) setState(() => _isPlaying = s.playing);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final maxVal = _duration.inMilliseconds.toDouble().clamp(1.0, double.infinity);
    final curVal = _position.inMilliseconds.toDouble().clamp(0.0, maxVal);

    return SizedBox(
      width: 220,
      child: Row(
        children: [
          IconButton(
            onPressed: () => _isPlaying ? _player.pause() : _player.play(),
            icon: Icon(
              _isPlaying ? Icons.pause_circle_rounded : Icons.play_circle_rounded,
              color: Colors.white, size: 38,
            ),
            padding: EdgeInsets.zero,
          ),
          Expanded(
            child: Column(
              children: [
                SliderTheme(
                  data: SliderThemeData(
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                    trackHeight: 3,
                  ),
                  child: Slider(
                    value: curVal,
                    max: maxVal,
                    activeColor: Colors.white,
                    inactiveColor: Colors.white30,
                    onChanged: (v) => _player.seek(Duration(milliseconds: v.toInt())),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_fmt(_position), style: const TextStyle(color: Colors.white70, fontSize: 10)),
                      Text(_fmt(_duration), style: const TextStyle(color: Colors.white70, fontSize: 10)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
