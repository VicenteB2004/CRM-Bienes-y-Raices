import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/mock/mock_properties.dart';
import '../../data/models/property.dart';
import '../widgets/property_card.dart';

/// Vistas disponibles en el encabezado.
///
/// Solo `lista` está disponible en este Issue. La vista `mapa` se
/// muestra en el selector, pero no implementa mapa alguno.
enum _PropertiesView { lista, mapa }

/// Ventana principal de Inmuebles.
///
/// Presenta la cartera de inmuebles en tarjetas. Utiliza datos de
/// demostración separados de la interfaz mientras exista la fuente real.
class PropertiesScreen extends StatefulWidget {
  const PropertiesScreen({super.key});

  @override
  State<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends State<PropertiesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Filtra la cartera de demostración por título, código o sector.
  ///
  /// La búsqueda es local y solo afecta lo que se muestra: no consulta
  /// la API ni aplica reglas comerciales.
  List<Property> get _visibleProperties {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) {
      return MockProperties.all;
    }
    return MockProperties.all.where((property) {
      return property.title.toLowerCase().contains(query) ||
          property.code.toLowerCase().contains(query) ||
          property.sector.toLowerCase().contains(query);
    }).toList();
  }

  void _onSearchChanged(String value) {
    setState(() => _query = value);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final properties = _visibleProperties;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(theme),
            const _ViewSelector(),
            _buildSearchField(),
            _buildResultsBar(theme, properties.length),
            Expanded(child: _buildList(properties)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Inmuebles',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Cartera comercial de propiedades',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const _AddPropertyButton(),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        key: const Key('properties_search_field'),
        controller: _searchController,
        onChanged: _onSearchChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Buscar por título, código o sector',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Limpiar',
                  icon: const Icon(Icons.close),
                  onPressed: _clearSearch,
                ),
        ),
      ),
    );
  }

  Widget _buildResultsBar(ThemeData theme, int total) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            total == 1 ? 'Mostrando 1 inmueble' : 'Mostrando $total inmuebles',
            key: const Key('properties_results_label'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              const Flexible(child: _SortMenu()),
              const Spacer(),
              const _FilterButton(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<Property> properties) {
    if (properties.isEmpty) {
      return const _EmptyResultsView();
    }

    return ListView.separated(
      key: const Key('properties_list'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: properties.length,
      separatorBuilder: (context, index) => const SizedBox(height: 14),
      itemBuilder: (context, index) =>
          PropertyCard(property: properties[index]),
    );
  }
}

/// Selector visual Lista/Mapa.
///
/// `Lista` es la vista activa de este Issue. `Mapa` permanece
/// deshabilitado: la vista de mapa corresponde a un Issue posterior.
class _ViewSelector extends StatelessWidget {
  const _ViewSelector();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: SegmentedButton<_PropertiesView>(
        key: const Key('properties_view_selector'),
        segments: const [
          ButtonSegment(
            value: _PropertiesView.lista,
            label: Text('Lista'),
            icon: Icon(Icons.view_list_rounded, size: 18),
          ),
          ButtonSegment(
            value: _PropertiesView.mapa,
            label: Text('Mapa'),
            icon: Icon(Icons.map_outlined, size: 18),
            enabled: false,
          ),
        ],
        selected: const {_PropertiesView.lista},
        onSelectionChanged: (selection) {},
        style: const ButtonStyle(
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}

/// Botón de alta de inmueble, solo visual en este Issue.
class _AddPropertyButton extends StatelessWidget {
  const _AddPropertyButton();

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: const Key('properties_add_button'),
      onPressed: null,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.secondary,
        disabledForegroundColor: Colors.white,
        minimumSize: const Size(48, 48),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: Semantics(
        button: true,
        label: 'Agregar inmueble',
        child: const Icon(Icons.add, size: 26),
      ),
    );
  }
}

/// Ordenamiento visual por relevancia.
///
/// El orden de demostración se conserva; no se aplican reglas de
/// ordenamiento propias del negocio.
class _SortMenu extends StatelessWidget {
  const _SortMenu();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopupMenuButton<String>(
      key: const Key('properties_sort_button'),
      tooltip: 'Ordenar',
      initialValue: 'Relevancia',
      onSelected: (value) {},
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: 'Relevancia',
          child: Text('Relevancia'),
        ),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.sort, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              'Relevancia',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Botón de filtros, solo visual en este Issue.
class _FilterButton extends StatelessWidget {
  const _FilterButton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton.icon(
      key: const Key('properties_filter_button'),
      onPressed: null,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.secondary,
        disabledForegroundColor: AppColors.secondary,
      ),
      icon: const Icon(Icons.tune_outlined, size: 20),
      label: Text(
        'Filtrar',
        style: theme.textTheme.labelLarge?.copyWith(
          color: AppColors.secondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Estado sin coincidencias para la búsqueda local.
class _EmptyResultsView extends StatelessWidget {
  const _EmptyResultsView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_outlined,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No se encontraron inmuebles',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Prueba con otro título, código o sector.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}