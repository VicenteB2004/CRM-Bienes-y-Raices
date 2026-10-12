import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/shell/app_shell.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/properties_controller.dart';
import '../widgets/property_card.dart';

/// Ventana principal de Inmuebles.
///
/// Presenta la cartera de inmuebles en tarjetas. Obtiene los datos
/// desde la API mediante [PropertiesController].
class PropertiesScreen extends ConsumerStatefulWidget {
  const PropertiesScreen({super.key});

  @override
  ConsumerState<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends ConsumerState<PropertiesScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    // Carga inicial al montar la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(propertiesControllerProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    // La búsqueda se ejecuta tras una pausa breve para no enviar una
    // solicitud por cada pulsación.
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        ref.read(propertiesControllerProvider.notifier).search(value);
      }
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    ref.read(propertiesControllerProvider.notifier).search('');
  }

  void _retry() {
    ref.read(propertiesControllerProvider.notifier).retry();
  }

  void _openDetail(String propertyId) {
    context.push('${AppShellDestination.properties.path}/$propertyId');
  }

  void _openCreate() {
    context.push('${AppShellDestination.properties.path}/new');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(propertiesControllerProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(theme),
            const _ViewSelector(),
            _buildSearchField(),
            _buildResultsBar(theme, state),
            Expanded(child: _buildList(theme, state)),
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
          _AddPropertyButton(onPressed: _openCreate),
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
          hintText: 'Buscar por código',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  key: const Key('properties_search_clear'),
                  tooltip: 'Limpiar',
                  icon: const Icon(Icons.close),
                  onPressed: _clearSearch,
                ),
        ),
      ),
    );
  }

  Widget _buildResultsBar(ThemeData theme, PropertiesState state) {
    final total = state.totalItems;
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

  Widget _buildList(ThemeData theme, PropertiesState state) {
    if (state.isLoading) {
      return const _LoadingView();
    }

    if (state.error != null) {
      return _ErrorView(message: state.error!, onRetry: _retry);
    }

    if (state.properties.isEmpty) {
      return const _EmptyResultsView();
    }

    return ListView.separated(
      key: const Key('properties_list'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: state.properties.length,
      separatorBuilder: (context, index) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final property = state.properties[index];
        return PropertyCard(
          property: property,
          onTap: () => _openDetail(property.id),
        );
      },
    );
  }
}

/// Vista de carga inicial.
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}

/// Vista de error con opción de reintento.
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
            const Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No se pudieron cargar los inmuebles',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Estado sin coincidencias para la búsqueda.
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
              'Prueba con otro código.',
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

enum _PropertiesView { lista, mapa }

/// Botón de alta de inmueble.
///
/// Abre el formulario de creación mediante [onPressed].
class _AddPropertyButton extends StatelessWidget {
  const _AddPropertyButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: const Key('properties_add_button'),
      onPressed: onPressed,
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
/// El backend no expone parámetros de ordenamiento (devuelve los inmuebles
/// ordenados por código), por lo que este control permanece deshabilitado
/// hasta que el contrato lo permita.
class _SortMenu extends StatelessWidget {
  const _SortMenu();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopupMenuButton<String>(
      key: const Key('properties_sort_button'),
      enabled: false,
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

/// Botón de filtros.
///
/// El backend solo admite paginación y `Search`; no hay filtros por tipo,
/// estado u otros campos, por lo que permanece deshabilitado hasta que el
/// contrato los soporte.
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
        disabledForegroundColor: AppColors.textSecondary,
      ),
      icon: const Icon(Icons.tune_outlined, size: 20),
      label: Text(
        'Filtrar',
        style: theme.textTheme.labelLarge?.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}