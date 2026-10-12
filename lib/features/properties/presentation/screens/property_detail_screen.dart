import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/models/property.dart';
import '../../data/models/property_options.dart';
import '../providers/properties_controller.dart';
import '../widgets/property_empty_state.dart';

/// Detalle de un inmueble consultado desde `GET /api/properties/{id}`.
///
/// La ficha organiza la información en seis pestañas horizontales. Solo la
/// pestaña Detalles muestra datos reales; las demás están pendientes de
/// integración con el backend y presentan estados vacíos explícitos.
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
        data: (property) => _DetailTabs(property: property),
      ),
    );
  }
}

/// Encabezado fijo, barra de pestañas y contenido de la sección activa.
class _DetailTabs extends StatelessWidget {
  const _DetailTabs({required this.property});

  final Property property;

  static const List<String> _tabLabels = <String>[
    'Detalles',
    'Clientes',
    'Documentos',
    'Historial',
    'Publicaciones',
    'Notas',
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabLabels.length,
      child: Column(
        children: [
          _DetailHeader(property: property),
          TabBar(
            isScrollable: true,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            labelStyle: const TextStyle(fontWeight: FontWeight.w600),
            tabs: [for (final label in _tabLabels) Tab(text: label)],
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(
            child: TabBarView(
              children: [
                _DetailsTab(property: property),
                const _PendingTab(
                  emptyKey: Key('property_section_clientes'),
                  title: 'Clientes',
                  message:
                      'La gestión de clientes vinculados y posibles interesados '
                      'estará disponible cuando exista soporte en el backend.',
                ),
                const _PendingTab(
                  emptyKey: Key('property_section_documentos'),
                  title: 'Documentos',
                  message:
                      'La gestión documental estará disponible cuando exista '
                      'soporte en el backend.',
                ),
                const _PendingTab(
                  emptyKey: Key('property_section_historial'),
                  title: 'Historial',
                  message:
                      'El historial de cambios estará disponible cuando exista '
                      'soporte en el backend.',
                ),
                const _PendingTab(
                  emptyKey: Key('property_section_publicaciones'),
                  title: 'Publicaciones',
                  message:
                      'Las publicaciones en portales estarán disponibles cuando '
                      'exista soporte en el backend.',
                ),
                const _PendingTab(
                  emptyKey: Key('property_section_notas'),
                  title: 'Notas',
                  message:
                      'Las notas estarán disponibles cuando exista soporte en '
                      'el backend.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Encabezado con los datos reales disponibles y las acciones de la ficha.
///
/// Las acciones sin implementación real aparecen deshabilitadas con una
/// indicación de que todavía no están disponibles.
class _DetailHeader extends StatelessWidget {
  const _DetailHeader({required this.property});

  final Property property;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          if (property.businessTypes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in property.businessTypes)
                  _accentChip(PropertyOptions.label(type)),
              ],
            ),
          ],
          if (_filled(property.propertyType) ||
              _filled(property.availability) ||
              _filled(property.physicalStatus) ||
              _filled(property.label)) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (_filled(property.propertyType))
                  _softChip(PropertyOptions.label(property.propertyType)),
                if (_filled(property.availability))
                  _softChip(PropertyOptions.label(property.availability)),
                if (_filled(property.physicalStatus))
                  _softChip(PropertyOptions.label(property.physicalStatus)),
                if (_filled(property.label))
                  _softChip(PropertyOptions.label(property.label)),
              ],
            ),
          ],
          const SizedBox(height: 8),
          const _HeaderActions(),
        ],
      ),
    );
  }
}

/// Acciones de la ficha. Ninguna tiene soporte real todavía.
class _HeaderActions extends StatelessWidget {
  const _HeaderActions();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: const [
        _DisabledAction(icon: Icons.picture_as_pdf_outlined, label: 'PDF'),
        _DisabledAction(icon: Icons.mail_outline, label: 'Correo'),
        _DisabledAction(icon: Icons.share_outlined, label: 'Compartir'),
      ],
    );
  }
}

class _DisabledAction extends StatelessWidget {
  const _DisabledAction({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: null,
      tooltip: '$label: no disponible',
      icon: Icon(icon),
    );
  }
}

/// Pestaña Detalles: multimedia y las secciones reales del inmueble.
class _DetailsTab extends StatelessWidget {
  const _DetailsTab({required this.property});

  final Property property;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Section(
          title: 'Multimedia',
          children: [
            const PropertyEmptyState(
              key: Key('property_section_multimedia'),
              icon: Icons.photo_library_outlined,
              title: 'Sin imágenes',
              message:
                  'Este inmueble todavía no tiene fotografías. La carga de '
                  'imágenes estará disponible cuando exista soporte en el '
                  'backend.',
            ),
          ],
        ),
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
                    _softChip(PropertyOptions.label(type)),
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
                    _softChip(feature.name),
                ],
              ),
            ],
          ),
      ],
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

/// Pestaña pendiente de integración con un estado vacío explícito.
class _PendingTab extends StatelessWidget {
  const _PendingTab({
    required this.emptyKey,
    required this.title,
    required this.message,
  });

  final Key emptyKey;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: PropertyEmptyState(
                key: emptyKey,
                icon: Icons.construction_outlined,
                title: title,
                message: message,
              ),
            ),
          ),
        );
      },
    );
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

bool _filled(String? value) => value != null && value.isNotEmpty;

Widget _softChip(String label) {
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

Widget _accentChip(String label) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.secondary.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: AppColors.secondary,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
