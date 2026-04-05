import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// First non-video URL from API `media_urls` (images only).
String? firstImageUrlFromMediaList(dynamic mediaUrls) {
  if (mediaUrls is! List) return null;
  for (final x in mediaUrls) {
    final u = x.toString().trim();
    if (u.isEmpty) continue;
    final path = u.split('?').first.toLowerCase();
    if (path.endsWith('.mp4') || path.endsWith('.webm') || path.endsWith('.mov')) {
      continue;
    }
    return u;
  }
  return null;
}

/// Small square preview for event / application tables.
class EventTableThumbnail extends StatelessWidget {
  const EventTableThumbnail({
    super.key,
    required this.imageUrl,
    this.onTap,
    this.size = 52,
  });

  final String? imageUrl;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    final hasUrl = url != null && url.isNotEmpty;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            width: size,
            height: size,
            child: hasUrl
                ? Image.network(
                    url,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    webHtmlElementStrategy:
                        kIsWeb ? WebHtmlElementStrategy.prefer : WebHtmlElementStrategy.never,
                    errorBuilder: (_, __, ___) => _placeholder(),
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return const ColoredBox(
                        color: Color(0xFFF3F4F6),
                        child: Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF9CA3AF)),
                          ),
                        ),
                      );
                    },
                  )
                : _placeholder(),
          ),
        ),
      ),
    );
  }

  Widget _placeholder() {
    return const ColoredBox(
      color: Color(0xFFF3F4F6),
      child: Center(
        child: Icon(Icons.image_outlined, size: 24, color: Color(0xFF9CA3AF)),
      ),
    );
  }
}
