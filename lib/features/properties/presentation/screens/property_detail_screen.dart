import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/models/property.dart';
import '../../data/models/property_options.dart';
import '../providers/properties_controller.dart';

/// Detalle de un inmueble consultado desde `GET /api/properties/{id}`.
///
/// Muestra únicamente los campos que el backend entrega en el contrato;
/// no presenta precio, fotografías, asesor ni difusión.
class PropertyDetailScreen extends ConsumerWidget {
  const PropertyDetailScreen({super.key, required this.propertyId});

  final String propertyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(propertyDetailProvider(propertyId));

    return Scaffold(
      appBar: AppBar(title: const Text('Inmueble')),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorView(
          message: propertiesErrorMessage(error),
          onRetry: () => ref.invalidate(propertyDetailProvider(propertyId)),
        ),
        data: (property) => _DetailContent(property: property),
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.property});

  final Property property;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          property.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Cód: ${property.code}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (_filled(property.propertyType))
              _chip(PropertyOptions.label(property.propertyType)),
            if (_filled(property.availability))
              _chip(PropertyOptions.label(property.availability)),
            if (_filled(property.physicalStatus))
              _chip(PropertyOptions.label(property.physicalStatus)),
            if (_filled(property.label))
              _chip(PropertyOptions.label(property.label)),
          ],
        ),
        const SizedBox(height: 20),
        _Section(
          title: 'Ubicación',
          children: [
            _info(theme, Icons.location_on_outlined, 'Localidad', property.locality),
            _info(theme, Icons.location_city_outlined, 'Ciudad', property.city),
            _info(theme, Icons.map_outlined, 'Zona', property.zone),
            _info(theme, Icons.public_outlined, 'Provincia', property.province),
            _info(theme, Icons.flag_outlined, 'País', property.country),
            _info(theme, Icons.markunread_mailbox_outlined, 'Código postal', property.postalCode),
            _info(theme, Icons.home_outlined, 'Dirección', property.address),
          ],
        ),
        _Section(
          title: 'Identificación',
          children: [
            _info(theme, Icons.badge_outlined, 'Identificador oficial', property.officialIdentifier),
            _info(theme, Icons.calendar_today_outlined, 'Año de construcción', property.yearBuilt?.toString()),
          ],
        ),
        _Section(
          title: 'Distribución',
          children: [
            _info(theme, Icons.bed_outlined, 'Habitaciones', _count(property.bedrooms)),
            _info(theme, Icons.bathtub_outlined, 'Baños', _count(property.bathrooms)),
            _info(theme, Icons.wc_outlined, 'Medios baños', _count(property.halfBathrooms)),
            _info(theme, Icons.garage_outlined, 'Garajes', _count(property.garages)),
            _info(theme, Icons.stairs_outlined, 'Piso', property.floor?.toString()),
          ],
        ),
        _Section(
          title: 'Áreas',
          children: [
            _info(theme, Icons.square_foot_outlined, 'Área útil', _area(property, property.privateArea)),
            _info(theme, Icons.crop_square_outlined, 'Área construida', _area(property, property.builtArea)),
            _info(theme, Icons.open_in_full_outlined, 'Área total', _area(property, property.totalArea)),
            _info(theme, Icons.straighten_outlined, 'Unidad de área', _filled(property.areaUnit) ? PropertyOptions.label(property.areaUnit) : null),
          ],
        ),
        if (property.businessTypes.isNotEmpty)
          _Section(
            title: 'Tipos de negocio',
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final type in property.businessTypes)
                    _chip(PropertyOptions.label(type)),
                ],
              ),
            ],
          ),
        if (property.features.isNotEmpty)
          _Section(
            title: 'Características',
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final feature in property.features)
                    _chip(feature.name),
                ],
              ),
            ],
          ),
      ],
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _info(
    ThemeData theme,
    IconData icon,
    String label,
    String? value,
  ) {
    final hasValue = value != null && value.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              hasValue ? value : '—',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static bool _filled(String? value) => value != null && value.isNotEmpty;

  static String? _count(int value) => value > 0 ? value.toString() : null;

  static String? _area(Property property, double? value) {
    if (value == null) {
      return null;
    }
    final text = value == value.roundToDouble()
        ? value.round().toString()
        : value.toStringAsFixed(2);
    final unit = _filled(property.areaUnit)
        ? PropertyOptions.label(property.areaUnit)
        : 'm²';
    return '$text $unit';
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ),
      ),
    );
  }
}
