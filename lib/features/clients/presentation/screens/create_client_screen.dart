import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/models/create_client_request.dart';
import '../providers/clients_controller.dart';
import '../providers/create_client_controller.dart';
import '../utils/client_formatters.dart';
import '../widgets/clients_filter_sheet.dart';

/// Formulario `Nuevo Cliente`.
///
/// Recoge los datos del cliente y los envía a `POST /api/clients` a través
/// de [CreateClientController]; nunca realiza HTTP directamente.
class ClientCreateScreen extends ConsumerStatefulWidget {
  const ClientCreateScreen({super.key});

  @override
  ConsumerState<ClientCreateScreen> createState() =>
      _ClientCreateScreenState();
}

class _ClientCreateScreenState extends ConsumerState<ClientCreateScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _firstName = TextEditingController();
  final TextEditingController _lastName = TextEditingController();
  final TextEditingController _identityDocument = TextEditingController();
  final TextEditingController _birthDate = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _landlinePhone = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _referredBy = TextEditingController();
  final TextEditingController _city = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _observations = TextEditingController();

  DateTime? _birthDateValue;
  bool _allowEmail = CreateClientRequest.defaultAllowEmail;
  String _clientType = '';
  String _status = CreateClientRequest.defaultStatus;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    for (final controller in [
      _firstName,
      _lastName,
      _identityDocument,
      _birthDate,
      _phone,
      _landlinePhone,
      _email,
      _referredBy,
      _city,
      _address,
      _observations,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _birthDateValue ?? DateTime(now.year - 30),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (selected != null) {
      setState(() {
        _birthDateValue = selected;
        _birthDate.text = formatDateOnly(selected);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final request = CreateClientRequest(
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      identityDocument: _identityDocument.text,
      birthDate: _birthDateValue,
      phone: _phone.text,
      landlinePhone: _landlinePhone.text,
      email: _email.text,
      allowEmail: _allowEmail,
      clientType: _clientType.isEmpty ? null : _clientType,
      status: _status,
      referredBy: _referredBy.text,
      city: _city.text,
      address: _address.text,
      observations: _observations.text,
    );

    final created = await ref
        .read(createClientControllerProvider.notifier)
        .create(request);

    if (created && mounted) {
      ref.read(clientsControllerProvider.notifier).load();
      context.pop();
    }
  }

  String? _required(String? value, String message) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  String? _emailValidator(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Ingresa un correo válido';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(createClientControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nuevo Cliente',
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Registro ágil de contacto',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _sectionTitle('Información personal'),
              _formGrid([
                _textField(
                  key: const Key('create_client_first_name'),
                  controller: _firstName,
                  label: 'Nombres',
                  required: true,
                  validator: (v) => _required(v, 'Ingresa los nombres'),
                ),
                _textField(
                  key: const Key('create_client_last_name'),
                  controller: _lastName,
                  label: 'Apellidos',
                  required: true,
                  validator: (v) => _required(v, 'Ingresa los apellidos'),
                ),
                _textField(
                  key: const Key('create_client_identity_document'),
                  controller: _identityDocument,
                  label: 'C.I. / RUC',
                  inputType: TextInputType.text,
                ),
                _textField(
                  key: const Key('create_client_birth_date'),
                  controller: _birthDate,
                  label: 'Fecha de nacimiento',
                  readOnly: true,
                  onTap: _pickBirthDate,
                  suffix: Icons.calendar_today_outlined,
                ),
              ]),
              const SizedBox(height: 20),
              _sectionTitle('Contacto'),
              _formGrid([
                _textField(
                  key: const Key('create_client_phone'),
                  controller: _phone,
                  label: 'Móvil / WhatsApp',
                  inputType: TextInputType.phone,
                ),
                _textField(
                  key: const Key('create_client_landline_phone'),
                  controller: _landlinePhone,
                  label: 'Teléfono convencional',
                  inputType: TextInputType.phone,
                ),
                _textField(
                  key: const Key('create_client_email'),
                  controller: _email,
                  label: 'Correo electrónico',
                  inputType: TextInputType.emailAddress,
                  validator: _emailValidator,
                ),
              ]),
              const SizedBox(height: 4),
              SwitchListTile(
                key: const Key('create_client_allow_email'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Permitir envíos por correo',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                value: _allowEmail,
                onChanged: (value) => setState(() => _allowEmail = value),
              ),
              const SizedBox(height: 16),
              _sectionTitle('Gestión Comercial & CRM'),
              _formGrid([
                _dropdown(
                  key: const Key('create_client_client_type'),
                  label: 'Tipo de cliente',
                  value: _clientType,
                  values: clientTypeValues,
                  includeEmpty: true,
                  emptyLabel: 'Sin especificar',
                  onChanged: (v) => setState(() => _clientType = v),
                ),
                _dropdown(
                  key: const Key('create_client_status'),
                  label: 'Estado comercial',
                  value: _status,
                  values: clientStatusValues,
                  onChanged: (v) => setState(() => _status = v),
                ),
                _readOnlyField(
                  label: 'Embudo',
                  value: CreateClientRequest.defaultFunnel,
                ),
                _readOnlyField(
                  label: 'Asesor encargado',
                  value: 'Usuario autenticado',
                ),
                _readOnlyField(
                  label: 'Medio de captación',
                  value: CreateClientRequest.defaultSourcingChannel,
                ),
                _textField(
                  key: const Key('create_client_referred_by'),
                  controller: _referredBy,
                  label: 'Referido por',
                  hint: 'sin datos',
                ),
              ]),
              const SizedBox(height: 20),
              _sectionTitle('Ubicación'),
              _formGrid([
                _textField(
                  key: const Key('create_client_city'),
                  controller: _city,
                  label: 'Ciudad',
                ),
                _textField(
                  key: const Key('create_client_address'),
                  controller: _address,
                  label: 'Dirección completa',
                ),
              ]),
              const SizedBox(height: 20),
              _sectionTitle('Detalles'),
              _textField(
                key: const Key('create_client_observations'),
                controller: _observations,
                label: 'Observaciones internas',
                maxLines: 4,
                textInputAction: TextInputAction.newline,
              ),
              const SizedBox(height: 24),
              if (state.error != null) ...[
                _ErrorPanel(message: state.error!),
                const SizedBox(height: 16),
              ],
              FilledButton(
                key: const Key('create_client_submit'),
                onPressed: state.isSubmitting ? null : _submit,
                child: state.isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Guardar Cliente'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  /// Coloca los campos en una columna sencilla en pantallas estrechas y en
  /// dos columnas cuando el espacio horizontal disponible lo permite.
  Widget _formGrid(List<Widget> fields) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final twoColumns = constraints.maxWidth >= 560;
        final childWidth = twoColumns
            ? (constraints.maxWidth - spacing) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final field in fields)
              SizedBox(width: childWidth, child: field),
          ],
        );
      },
    );
  }

  Widget _textField({
    required Key key,
    required TextEditingController controller,
    required String label,
    TextInputType? inputType,
    bool readOnly = false,
    bool required = false,
    String? hint,
    IconData? suffix,
    VoidCallback? onTap,
    String? Function(String?)? validator,
    int maxLines = 1,
    TextInputAction textInputAction = TextInputAction.next,
  }) {
    return TextFormField(
      key: key,
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      keyboardType: inputType,
      maxLines: maxLines,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        labelText: required ? '$label *' : label,
        hintText: hint,
        suffixIcon: suffix == null ? null : Icon(suffix, size: 20),
      ),
      validator: validator,
    );
  }

  Widget _dropdown({
    required Key key,
    required String label,
    required String value,
    required List<String> values,
    required ValueChanged<String> onChanged,
    bool includeEmpty = false,
    String emptyLabel = 'Sin especificar',
  }) {
    return DropdownButtonFormField<String>(
      key: key,
      initialValue: value,
      decoration: InputDecoration(labelText: label, isDense: true),
      items: [
        if (includeEmpty)
          DropdownMenuItem(value: '', child: Text(emptyLabel)),
        for (final v in values) DropdownMenuItem(value: v, child: Text(v)),
      ],
      onChanged: (selected) {
        if (selected != null) {
          onChanged(selected);
        }
      },
    );
  }

  Widget _readOnlyField({required String label, required String value}) {
    return TextFormField(
      initialValue: value,
      enabled: false,
      decoration: InputDecoration(labelText: label),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: Text(
        message,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: AppColors.error,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}