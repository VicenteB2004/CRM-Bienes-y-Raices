import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

/// Carrusel de fotografías de la tarjeta de inmueble.
///
/// Permite recorrer las fotos con el dedo y muestra la posición actual.
/// Los controles `Etiquetar` y `⋮` son únicamente visuales: la gestión de
/// fotografías no forma parte de este Issue.
class PropertyPhotoCarousel extends StatefulWidget {
  const PropertyPhotoCarousel({super.key, required this.photos});

  /// Fotografías del inmueble. La primera es la principal.
  final List<String> photos;

  @override
  State<PropertyPhotoCarousel> createState() => _PropertyPhotoCarouselState();
}

class _PropertyPhotoCarouselState extends State<PropertyPhotoCarousel> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    final total = photos.length;

    return SizedBox(
      height: 190,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (total == 0)
            const _PhotoPlaceholder()
          else
            PageView.builder(
              key: const Key('property_photo_page_view'),
              controller: _controller,
              itemCount: total,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (context, index) => _NetworkPhoto(url: photos[index]),
            ),
          // La capa de indicadores es visual: no debe capturar el gesto
          // horizontal del carrusel.
          IgnorePointer(
            child: Stack(
              fit: StackFit.expand,
              children: [
                const _PhotoOverlay(),
                Positioned(
                  left: 12,
                  top: 12,
                  child: _PhotoCounter(
                    key: const Key('property_photo_counter'),
                    current: total == 0 ? 0 : _index + 1,
                    total: total,
                  ),
                ),
                const Positioned(
                  top: 10,
                  right: 8,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _OverlayAction(
                        icon: Icons.photo_camera_back_outlined,
                        label: 'Etiquetar',
                      ),
                      SizedBox(width: 8),
                      _OverlayAction(icon: Icons.more_vert, label: null),
                    ],
                  ),
                ),
                if (total > 1)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 12,
                    child: _PhotoDots(count: total, index: _index),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Degradado que mejora la legibilidad de los indicadores sobre la foto.
class _PhotoOverlay extends StatelessWidget {
  const _PhotoOverlay();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x66000000),
            Color(0x00000000),
            Color(0x66000000),
          ],
          stops: [0, 0.45, 1],
        ),
      ),
    );
  }
}

class _NetworkPhoto extends StatelessWidget {
  const _NetworkPhoto({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const _PhotoPlaceholder(),
      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          return child;
        }
        return const _PhotoPlaceholder();
      },
    );
  }
}

/// Marcador visual cuando no hay fotografía disponible.
class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.primary.withValues(alpha: 0.08),
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 32,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// Indicador `1/6` de la fotografía actual.
class _PhotoCounter extends StatelessWidget {
  const _PhotoCounter({
    super.key,
    required this.current,
    required this.total,
  });

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          '$current/$total',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Acción visual sobre la fotografía (`Etiquetar` u opciones).
class _OverlayAction extends StatelessWidget {
  const _OverlayAction({required this.icon, this.label});

  final IconData icon;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: label == null ? 8 : 10,
          vertical: 6,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Colors.white),
            if (label != null) ...[
              const SizedBox(width: 6),
              Text(
                label!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Puntos de paginación del carrusel.
class _PhotoDots extends StatelessWidget {
  const _PhotoDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final visible = count > _PhotoCarouselDots.maxDots
        ? _PhotoCarouselDots.maxDots
        : count;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(visible, (position) {
        final active = position == index;
        return Container(
          width: active ? 16 : 6,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.white70,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

/// Límite de puntos visibles del carrusel.
abstract final class _PhotoCarouselDots {
  static const int maxDots = 10;
}