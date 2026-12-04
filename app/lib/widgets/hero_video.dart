import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../core/theme.dart';
import 'brand.dart';

/// Ana sayfa videosu: sessiz, döngülü, otomatik oynar (tarayıcılar yalnızca
/// sessiz videonun kendiliğinden oynamasına izin verir). "Sesli izle" ile
/// tam ekran, sesli ve kontrollü oynatılır. Video yüklenemezse [fallback] gösterilir.
class HeroVideo extends StatefulWidget {
  const HeroVideo({
    super.key,
    required this.url,
    required this.fallback,
    this.width = 420,
    this.poster,
    this.maxHeight = 620,
  });
  final String url;
  final Widget fallback;
  final double width;

  /// Video yüklenirken gösterilen ilk kare (dikey 9:16 kabul edilir).
  final String? poster;
  final double maxHeight;

  @override
  State<HeroVideo> createState() => _HeroVideoState();
}

class _HeroVideoState extends State<HeroVideo> {
  VideoPlayerController? _c;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void didUpdateWidget(HeroVideo old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) {
      _c?.dispose();
      _c = null;
      _failed = false;
      _init();
    }
  }

  Future<void> _init() async {
    final c = VideoPlayerController.networkUrl(
      Uri.parse(widget.url),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    try {
      await c.initialize();
      await c.setVolume(0);
      await c.setLooping(true);
      if (!mounted) {
        await c.dispose();
        return;
      }
      // "Hareketi azalt" tercihi açıksa otomatik oynatma.
      if (!MediaQuery.of(context).disableAnimations) await c.play();
      setState(() => _c = c);
    } catch (_) {
      await c.dispose();
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  Future<void> _watchWithSound() async {
    final c = _c;
    if (c == null) return;
    await c.seekTo(Duration.zero);
    await c.setVolume(1);
    await c.play();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierColor: const Color(0xE6202020),
      builder: (_) => _SoundDialog(controller: c),
    );
    await c.setVolume(0);
    if (!c.value.isPlaying) await c.play();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    if (_failed) return widget.fallback;
    final ratio = (c == null || c.value.aspectRatio == 0)
        ? (widget.poster != null ? 464 / 832 : 4 / 5)
        : c.value.aspectRatio.clamp(0.56, 1.0).toDouble();
    // Dikey videolar ekranı taşmasın: yükseklik sınırı.
    final w = widget.width < widget.maxHeight * ratio
        ? widget.width
        : widget.maxHeight * ratio;
    return SizedBox(
      width: w + 40,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -w * 0.08,
            top: -w * 0.08,
            child: Dot(w * 0.6, Brand.limon),
          ),
          Positioned(
            right: -w * 0.06,
            bottom: -w * 0.1,
            child: Dot(w * 0.42, Brand.mercan),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: Transform.rotate(
              angle: -0.025,
              child: Container(
                decoration: const BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x40202020),
                      blurRadius: 40,
                      offset: Offset(0, 20),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: AspectRatio(
                    aspectRatio: ratio.toDouble(),
                    child: c == null
                        ? Container(
                            color: Brand.kobalt,
                            child: widget.poster != null
                                ? Image.network(
                                    widget.poster!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const SizedBox(),
                                  )
                                : const Center(
                                    child: CircularProgressIndicator(
                                      color: Brand.limon,
                                    ),
                                  ),
                          )
                        : Stack(
                            fit: StackFit.expand,
                            children: [
                              FittedBox(
                                fit: BoxFit.cover,
                                child: SizedBox(
                                  width: c.value.size.width,
                                  height: c.value.size.height,
                                  child: VideoPlayer(c),
                                ),
                              ),
                              // Alt kısımda okunabilirlik için hafif karartma
                              const DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.center,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0x00202020),
                                      Color(0x99202020),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 18,
                                bottom: 18,
                                child: FilledButton.icon(
                                  onPressed: _watchWithSound,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Brand.limon,
                                    foregroundColor: Brand.kobalt,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 12,
                                    ),
                                  ),
                                  icon: const Icon(Icons.volume_up_rounded),
                                  label: const Text('Sesli izle'),
                                ),
                              ),
                              if (!c.value.isPlaying)
                                Center(
                                  child: IconButton.filled(
                                    iconSize: 40,
                                    style: IconButton.styleFrom(
                                      backgroundColor: Brand.krem,
                                      foregroundColor: Brand.kobalt,
                                    ),
                                    onPressed: () async {
                                      await c.play();
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.play_arrow_rounded),
                                  ),
                                ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            right: 0,
            top: 24,
            child: Sticker(
              'PROGRAMIM DOLU.',
              color: Brand.beyaz,
              textColor: Brand.kobalt,
              angle: 0.08,
            ),
          ),
          const Positioned(
            left: 0,
            bottom: 90,
            child: Sticker('HAYAT SENİN!', angle: -0.08),
          ),
        ],
      ),
    );
  }
}

class _SoundDialog extends StatefulWidget {
  const _SoundDialog({required this.controller});
  final VideoPlayerController controller;

  @override
  State<_SoundDialog> createState() => _SoundDialogState();
}

class _SoundDialogState extends State<_SoundDialog> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_tick);
  }

  void _tick() => setState(() {});

  @override
  void dispose() {
    widget.controller.removeListener(_tick);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final size = MediaQuery.sizeOf(context);
    final ratio = c.value.aspectRatio == 0 ? 16 / 9 : c.value.aspectRatio;
    final maxW = size.width * 0.9;
    final maxH = size.height * 0.8;
    var w = maxW;
    var h = w / ratio;
    if (h > maxH) {
      h = maxH;
      w = h * ratio;
    }
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              color: Brand.krem,
              iconSize: 32,
              tooltip: 'Kapat',
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              width: w,
              height: h,
              child: GestureDetector(
                onTap: () => c.value.isPlaying ? c.pause() : c.play(),
                child: VideoPlayer(c),
              ),
            ),
          ),
          SizedBox(
            width: w,
            child: Row(
              children: [
                IconButton(
                  color: Brand.krem,
                  onPressed: () => c.value.isPlaying ? c.pause() : c.play(),
                  icon: Icon(
                    c.value.isPlaying ? Icons.pause : Icons.play_arrow,
                  ),
                ),
                Expanded(
                  child: VideoProgressIndicator(
                    c,
                    allowScrubbing: true,
                    colors: const VideoProgressColors(
                      playedColor: Brand.limon,
                      bufferedColor: Color(0x55F5EFDD),
                      backgroundColor: Color(0x22F5EFDD),
                    ),
                  ),
                ),
                if (w > 520) ...[
                  const SizedBox(width: 12),
                  Text(
                    Brand.slogan,
                    style: BrandText.label(color: Brand.krem, size: 12),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
