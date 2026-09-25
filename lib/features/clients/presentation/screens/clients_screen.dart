import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/shell/app_shell.dart';
import '../../../../app/theme/app_colors.dart';
import '../../data/models/client.dart';
import '../providers/clients_controller.dart';
import '../widgets/client_card.dart';
import '../widgets/clients_filter_sheet.dart';

/// Vista principal de clientes.
///
/// Consulta los clientes reales vía `GET /api/clients` a través de
/// [ClientsController]; nunca realiza HTTP directamente.
class ClientsScreen extends ConsumerStatefulWidget {
  const ClientsScreen({super.key});

  @override
  ConsumerState<ClientsScreen> createState() => _ClientsScreenState();
}

enum _ClientsView { lista, conjunto }

class _ClientsScreenState extends ConsumerState<ClientsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;
  _ClientsView _view = _ClientsView.lista;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_searchTextChanged);
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(clientsControllerProvider.notifier).load();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController
      ..removeListener(_searchTextChanged)
      ..dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _searchTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        ref.read(clientsControllerProvider.notifier).search(value);
      }
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    ref.read(clientsControllerProvider.notifier).search('');
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 300) {
      ref.read(clientsControllerProvider.notifier).loadMore();
    }
  }

  void _openClient(Client client) {
    context.push('${AppShellDestination.clients.path}/${client.id}');
  }

  Future<void> _openFilters(ClientsState state) async {
    final result = await showModalBottomSheet<ClientFilters>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ClientsFilterSheet(
        initial: ClientFilters(
          status: state.status,
          clientType: state.clientType,
          funnel: state.funnel,
        ),
      ),
    );
    if (result != null) {
      await ref.read(clientsControllerProvider.notifier).applyFilters(
            status: result.status,
            clientType: result.clientType,
            funnel: result.funnel,
          );
    }
  }

  void _showCreationComingSoon() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('La creación de clientes estará disponible próximamente.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(clientsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clientes'),
        actions: [
          IconButton(
            tooltip: 'Nuevo cliente',
            icon: const Icon(Icons.add),
            onPressed: _showCreationComingSoon,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ViewSelector(
            selected: _view,
            onChanged: (view) => setState(() => _view = view),
          ),
          if (_view == _ClientsView.lista) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                key: const Key('clients_search_field'),
                controller: _searchController,
                onChanged: _onSearchChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Buscar clientes',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpiar',
                          icon: const Icon(Icons.close),
                          onPressed: _clearSearch,
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Total: ${state.totalItems} clientes',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _openFilters(state),
                    icon: const Icon(Icons.filter_list_outlined, size: 20),
                    label: const Text('Filtrar'),
                  ),
                ],
              ),
            ),
            Expanded(child: _buildListArea(state, theme)),
          ] else
            const Expanded(child: _ConjuntoView()),
        ],
      ),
    );
  }

  Widget _buildListArea(ClientsState state, ThemeData theme) {
    if (state.isLoading && state.clients.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null && state.clients.isEmpty) {
      return _ErrorView(
        message: state.error!,
        onRetry: () => ref.read(clientsControllerProvider.notifier).load(),
      );
    }

    if (state.isEmpty) {
      return _EmptyView(
        hasQuery: state.search.isNotEmpty ||
            state.status != null ||
            state.clientType != null ||
            state.funnel != null,
      );
    }

    final rows = _buildRows(state.clients);
    return ListView.builder(
      controller: _scrollController,
      itemCount: rows.length + (state.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= rows.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          );
        }
        final row = rows[index];
        if (row.header != null) {
          return _SectionHeader(label: row.header!);
        }
        final client = row.client!;
        return ClientCard(client: client, onTap: () => _openClient(client));
      },
    );
  }

  List<_ClientRow> _buildRows(List<Client> clients) {
    final rows = <_ClientRow>[];
    String? currentInitial;
    for (final client in clients) {
      final initial = _initialOf(client.lastName);
      if (initial != currentInitial) {
        rows.add(_ClientRow.header(initial));
        currentInitial = initial;
      }
      rows.add(_ClientRow.client(client));
    }
    return rows;
  }

  String _initialOf(String lastName) {
    final trimmed = lastName.trim();
    if (trimmed.isEmpty) {
      return '•';
    }
    return trimmed[0].toUpperCase();
  }
}

class _ViewSelector extends StatelessWidget {
  const _ViewSelector({required this.selected, required this.onChanged});

  final _ClientsView selected;
  final ValueChanged<_ClientsView> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: SegmentedButton<_ClientsView>(
        segments: const [
          ButtonSegment(
            value: _ClientsView.lista,
            label: Text('Lista'),
            icon: Icon(Icons.view_list_outlined, size: 18),
          ),
          ButtonSegment(
            value: _ClientsView.conjunto,
            label: Text('Conjunto'),
            icon: Icon(Icons.account_tree_outlined, size: 18),
          ),
        ],
        selected: {selected},
        onSelectionChanged: (selection) => onChanged(selection.first),
        style: const ButtonStyle(
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}

class _ClientRow {
  _ClientRow.header(this.header) : client = null;
  _ClientRow.client(this.client) : header = null;

  final String? header;
  final Client? client;
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      color: AppColors.background,
      child: Text(
        label,
        style: theme.textTheme.labelLarge?.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.hasQuery});

  final bool hasQuery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasQuery ? Icons.search_off_outlined : Icons.people_outline,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              hasQuery ? 'No se encontraron clientes' : 'Aún no hay clientes registrados',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasQuery
                  ? 'Prueba con otra búsqueda o modifica los filtros.'
                  : 'Los clientes aparecerán aquí cuando existan.',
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

class _ConjuntoView extends StatelessWidget {
  const _ConjuntoView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_tree_outlined,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'La vista Conjunto estará disponible próximamente.',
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