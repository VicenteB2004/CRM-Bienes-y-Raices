import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

/// Filtros de clientes conectados al contrato del backend
/// (`status`, `clientType`, `funnel`).
class ClientFilters {
  const ClientFilters({this.status, this.clientType, this.funnel});

  final String? status;
  final String? clientType;
  final String? funnel;
}

/// Valores de los enums expuestos por el backend como cadenas.
const List<String> clientStatusValues = [
  'Nuevo',
  'EnProceso',
  'Convertido',
  'Recuperado',
  'Perdido',
];

const List<String> clientTypeValues = [
  'Comprador',
  'Vendedor',
  'Arrendador',
  'Arrendatario',
  'Propietario',
  'Comisionista',
  'Buscando',
  'ContactoWeb',
  'Codeudor',
  'Administrador',
  'Inquilino',
  'ContactoImportado',
  'ColegaBR',
  'ColegaAsociado',
  'Regularizacion',
  'Planos',
  'Practicante',
  'Otro',
  'AspAsesoresTravi',
  'Franquiciado',
  'AsesorTravi',
];

const List<String> clientFunnelValues = [
  'Clientes',
  'EmbudoCaptacion',
  'EmbudoVentas',
];

/// Panel de filtros de la vista de clientes.
class ClientsFilterSheet extends StatefulWidget {
  const ClientsFilterSheet({super.key, this.initial});

  final ClientFilters? initial;

  @override
  State<ClientsFilterSheet> createState() => _ClientsFilterSheetState();
}

class _ClientsFilterSheetState extends State<ClientsFilterSheet> {
  late String _status;
  late String _clientType;
  late String _funnel;

  @override
  void initState() {
    super.initState();
    _status = widget.initial?.status ?? '';
    _clientType = widget.initial?.clientType ?? '';
    _funnel = widget.initial?.funnel ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Filtrar clientes',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              _dropdown(
                label: 'Estado',
                value: _status,
                values: clientStatusValues,
                onChanged: (v) => setState(() => _status = v),
              ),
              const SizedBox(height: 12),
              _dropdown(
                label: 'Tipo de cliente',
                value: _clientType,
                values: clientTypeValues,
                onChanged: (v) => setState(() => _clientType = v),
              ),
              const SizedBox(height: 12),
              _dropdown(
                label: 'Embudo',
                value: _funnel,
                values: clientFunnelValues,
                onChanged: (v) => setState(() => _funnel = v),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context).pop(const ClientFilters()),
                    child: const Text('Limpiar'),
                  ),
                  const Spacer(),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(120, 54),
                    ),
                    onPressed: () => Navigator.of(context).pop(
                      ClientFilters(
                        status: _status.isEmpty ? null : _status,
                        clientType: _clientType.isEmpty ? null : _clientType,
                        funnel: _funnel.isEmpty ? null : _funnel,
                      ),
                    ),
                    child: const Text('Aplicar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required List<String> values,
    required ValueChanged<String> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label, isDense: true),
      items: [
        const DropdownMenuItem(value: '', child: Text('Todos')),
        for (final v in values) DropdownMenuItem(value: v, child: Text(v)),
      ],
      onChanged: (selected) {
        if (selected != null) {
          onChanged(selected);
        }
      },
    );
  }
}
