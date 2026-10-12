import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/models/create_property_request.dart';
import '../../data/models/property_options.dart';
import '../providers/create_property_controller.dart';
import '../providers/properties_controller.dart';

/// Formulario `Nuevo Inmueble`.
///
/// Recoge los datos del inmueble y los envía a `POST /api/properties` a
/// través de [CreatePropertyController]; nunca realiza HTTP directamente.
///
/// Las fotografías y la selección de características no se implementan: el
/// backend no expone operaciones para almacenar imágenes ni para listar las
/// características disponibles.
class PropertyCreateScreen extends ConsumerStatefulWidget {
  const PropertyCreateScreen({super.key});

  @override
  ConsumerState<PropertyCreateScreen> createState() =>
      _PropertyCreateScreenState();
}

class _PropertyCreateScreenState extends ConsumerState<PropertyCreateScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _title = TextEditingController();
  final TextEditingController _country = TextEditingController();
  final TextEditingController _province = TextEditingController();
  final TextEditingController _city = TextEditingController();
  final TextEditingController _locality = TextEditingController();
  final TextEditingController _zone = TextEditingController();
  final TextEditingController _postalCode = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _officialIdentifier = TextEditingController();
  final TextEditingController _yearBuilt = TextEditingController();
  final TextEditingController _bedrooms = TextEditingController();
  final TextEditingController _bathrooms = TextEditingController();
  final TextEditingController _halfBathrooms = TextEditingController();
  final TextEditingController _garages = TextEditingController();
  final TextEditingController _floor = TextEditingController();
  final TextEditingController _privateArea = TextEditingController();
  final TextEditingController _builtArea = TextEditingController();
  final TextEditingController _totalArea = TextEditingController();

  String? _propertyType;
  String _physicalStatus = '';
  final Set<String> _businessTypes = {};
  bool _showBusinessError = false;
  String _availability = PropertyOptions.defaultAvailability;
  String _label = PropertyOptions.defaultLabel;
  String _areaUnit = '';

  @override
  void dispose() {
    for (final controller in [
      _title,
      _country,
      _province,
      _city,
      _locality,
      _zone,
      _postalCode,
      _address,
      _officialIdentifier,
      _yearBuilt,
      _bedrooms,
      _bathrooms,
      _halfBathrooms,
      _garages,
      _floor,
      _privateArea,
      _builtArea,
      _totalArea,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final formValid = _formKey.currentState!.validate();
    final missingBusinessTypes = _businessTypes.isEmpty;
    setState(() => _showBusinessError = missingBusinessTypes);
    if (!formValid || missingBusinessTypes) {
      return;
    }

    final request = CreatePropertyRequest(
      title: _title.text.trim(),
      propertyType: _propertyType!,
      businessTypes: _businessTypes.toList(),
      physicalStatus: _physicalStatus,
      availability: _availability.isEmpty ? null : _availability,
      label: _label.isEmpty ? null : _label,
      country: _country.text,
      province: _province.text,
      city: _city.text,
      locality: _locality.text,
      zone: _zone.text,
      postalCode: _postalCode.text,
      address: _address.text,
      officialIdentifier: _officialIdentifier.text,
      yearBuilt: _parseInt(_yearBuilt.text),
      bedrooms: _parseInt(_bedrooms.text),
      bathrooms: _parseInt(_bathrooms.text),
      halfBathrooms: _parseInt(_halfBathrooms.text),
      garages: _parseInt(_garages.text),
      floor: _parseInt(_floor.text),
      privateArea: _parseDouble(_privateArea.text),
      builtArea: _parseDouble(_builtArea.text),
      totalArea: _parseDouble(_totalArea.text),
      areaUnit: _areaUnit.isEmpty ? null : _areaUnit,
    );

    final created = await ref
        .read(createPropertyControllerProvider.notifier)
        .create(request);

    if (created != null && mounted) {
      ref.read(propertiesControllerProvider.notifier).load();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Inmueble ${created.code} creado correctamente')),
      );
      context.pop();
    }
  }

  static int? _parseInt(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : int.tryParse(trimmed);
  }

  static double? _parseDouble(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : double.tryParse(trimmed);
  }

  String? _titleValidator(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Ingresa el título';
    }
    if (trimmed.length > 70) {
      return 'Máximo 70 caracteres';
    }
    return null;
  }

  String? _intValidator(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Ingresa un número entero';
    }
    if (parsed < 0) {
      return 'No puede ser negativo';
    }
    return null;
  }

  String? _nonNegativeDoubleValidator(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    final parsed = double.tryParse(trimmed.replaceAll(',', '.'));
    if (parsed == null) {
      return 'Ingresa un número';
    }
    if (parsed < 0) {
      return 'No puede ser negativo';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(createPropertyControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nuevo Inmueble',
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Registro de propiedad',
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
              _sectionTitle('Datos principales'),
              _textField(
                key: const Key('create_property_title'),
                controller: _title,
                label: 'Título',
                required: true,
                validator: _titleValidator,
              ),
              const SizedBox(height: 12),
              _dropdown(
                key: const Key('create_property_type'),
                label: 'Tipo de inmueble *',
                value: _propertyType,
                values: PropertyOptions.propertyTypeValues,
                onChanged: (v) => setState(() => _propertyType = v),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Selecciona el tipo de inmueble'
                    : null,
              ),
              const SizedBox(height: 12),
              _dropdown(
                key: const Key('create_property_physical_status'),
                label: 'Estado físico *',
                value: _physicalStatus.isEmpty ? null : _physicalStatus,
                values: PropertyOptions.physicalStatusValues,
                onChanged: (v) => setState(() => _physicalStatus = v ?? ''),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Selecciona el estado físico'
                    : null,
              ),
              const SizedBox(height: 16),
              _sectionTitle('Tipos de negocio *'),
              _businessTypeSelector(
                theme,
                _showBusinessError && _businessTypes.isEmpty
                    ? 'Selecciona al menos un tipo de negocio'
                    : null,
              ),
              const SizedBox(height: 20),
              _sectionTitle('Gestión comercial'),
              _formGrid([
                _dropdown(
                  key: const Key('create_property_availability'),
                  label: 'Disponibilidad',
                  value: _availability.isEmpty ? null : _availability,
                  values: PropertyOptions.availabilityValues,
                  onChanged: (v) => setState(() => _availability = v ?? ''),
                ),
                _dropdown(
                  key: const Key('create_property_label'),
                  label: 'Etiqueta',
                  value: _label.isEmpty ? null : _label,
                  values: PropertyOptions.labelValues,
                  onChanged: (v) => setState(() => _label = v ?? ''),
                ),
              ]),
              const SizedBox(height: 20),
              _sectionTitle('Ubicación'),
              _formGrid([
                _textField(
                  key: const Key('create_property_country'),
                  controller: _country,
                  label: 'País',
                ),
                _textField(
                  key: const Key('create_property_province'),
                  controller: _province,
                  label: 'Provincia',
                ),
                _textField(
                  key: const Key('create_property_city'),
                  controller: _city,
                  label: 'Ciudad',
                ),
                _textField(
                  key: const Key('create_property_locality'),
                  controller: _locality,
                  label: 'Localidad',
                ),
                _textField(
                  key: const Key('create_property_zone'),
                  controller: _zone,
                  label: 'Zona / sector',
                ),
                _textField(
                  key: const Key('create_property_postal_code'),
                  controller: _postalCode,
                  label: 'Código postal',
                ),
              ]),
              const SizedBox(height: 12),
              _textField(
                key: const Key('create_property_address'),
                controller: _address,
                label: 'Dirección',
              ),
              const SizedBox(height: 20),
              _sectionTitle('Identificación'),
              _formGrid([
                _textField(
                  key: const Key('create_property_official_identifier'),
                  controller: _officialIdentifier,
                  label: 'Identificador oficial',
                ),
                _textField(
                  key: const Key('create_property_year_built'),
                  controller: _yearBuilt,
                  label: 'Año de construcción',
                  inputType: TextInputType.number,
                  validator: _intValidator,
                ),
              ]),
              const SizedBox(height: 20),
              _sectionTitle('Distribución'),
              _formGrid([
                _textField(
                  key: const Key('create_property_bedrooms'),
                  controller: _bedrooms,
                  label: 'Habitaciones',
                  inputType: TextInputType.number,
                  validator: _intValidator,
                ),
                _textField(
                  key: const Key('create_property_bathrooms'),
                  controller: _bathrooms,
                  label: 'Baños',
                  inputType: TextInputType.number,
                  validator: _intValidator,
                ),
                _textField(
                  key: const Key('create_property_half_bathrooms'),
                  controller: _halfBathrooms,
                  label: 'Medios baños',
                  inputType: TextInputType.number,
                  validator: _intValidator,
                ),
                _textField(
                  key: const Key('create_property_garages'),
                  controller: _garages,
                  label: 'Garajes',
                  inputType: TextInputType.number,
                  validator: _intValidator,
                ),
                _textField(
                  key: const Key('create_property_floor'),
                  controller: _floor,
                  label: 'Piso',
                  inputType: TextInputType.number,
                  validator: _intValidator,
                ),
              ]),
              const SizedBox(height: 20),
              _sectionTitle('Áreas'),
              _formGrid([
                _textField(
                  key: const Key('create_property_private_area'),
                  controller: _privateArea,
                  label: 'Área útil',
                  inputType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: _nonNegativeDoubleValidator,
                ),
                _textField(
                  key: const Key('create_property_built_area'),
                  controller: _builtArea,
                  label: 'Área construida',
                  inputType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: _nonNegativeDoubleValidator,
                ),
                _textField(
                  key: const Key('create_property_total_area'),
                  controller: _totalArea,
                  label: 'Área total',
                  inputType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: _nonNegativeDoubleValidator,
                ),
                _dropdown(
                  key: const Key('create_property_area_unit'),
                  label: 'Unidad de área',
                  value: _areaUnit.isEmpty ? null : _areaUnit,
                  values: PropertyOptions.areaUnitValues,
                  labelBuilder: PropertyOptions.label,
                  onChanged: (v) => setState(() => _areaUnit = v ?? ''),
                ),
              ]),
              const SizedBox(height: 8),
              Text(
                'Las fotografías y la selección de características no están '
                'disponibles: el backend aún no expone esas operaciones.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              if (state.error != null) ...[
                _ErrorPanel(message: state.error!),
                const SizedBox(height: 16),
              ],
              FilledButton(
                key: const Key('create_property_submit'),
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
                    : const Text('Guardar Inmueble'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _businessTypeSelector(ThemeData theme, String? error) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final value in PropertyOptions.businessTypeValues)
              FilterChip(
                key: Key('create_property_business_${value.toLowerCase()}'),
                label: Text(PropertyOptions.label(value)),
                selected: _businessTypes.contains(value),
                onSelected: (selected) {
                  setState(() {
                    _showBusinessError = false;
                    if (selected) {
                      _businessTypes.add(value);
                    } else {
                      _businessTypes.remove(value);
                    }
                  });
                },
              ),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              error,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.error,
              ),
            ),
          ),
      ],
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
    bool required = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      key: key,
      controller: controller,
      keyboardType: inputType,
      decoration: InputDecoration(labelText: required ? '$label *' : label),
      validator: validator,
    );
  }

  Widget _dropdown({
    required Key key,
    required String label,
    required String? value,
    required List<String> values,
    required ValueChanged<String?> onChanged,
    String? Function(String?)? validator,
    String Function(String) labelBuilder = _identity,
  }) {
    return DropdownButtonFormField<String>(
      key: key,
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label, isDense: true),
      items: [
        for (final v in values)
          DropdownMenuItem(value: v, child: Text(labelBuilder(v))),
      ],
      onChanged: onChanged,
      validator: validator,
    );
  }

  static String _identity(String value) => value;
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
