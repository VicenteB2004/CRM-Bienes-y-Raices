import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/models/client.dart';
import '../providers/clients_controller.dart';
import '../utils/client_formatters.dart';
import '../widgets/client_contact_actions.dart';

/// Detalle de un cliente consultado desde `GET /api/clients/{id}`.
class ClientDetailScreen extends ConsumerWidget {
  const ClientDetailScreen({super.key, required this.clientId});

  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(clientDetailProvider(clientId));

    return Scaffold(
      appBar: AppBar(title: const Text('Cliente')),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorView(
          message: clientsErrorMessage(error),
          onRetry: () => ref.invalidate(clientDetailProvider(clientId)),
        ),
        data: (client) => _DetailContent(client: client),
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.client});

  final ClientDetail client;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasPhone = ClientContactActions.callUri(client.phone) != null &&
        ClientContactActions.whatsAppUri(client.phone) != null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          client.fullName,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (client.clientType != null) _chip(client.clientType!),
            _chip(client.status),
            _chip(client.funnel),
            _chip(client.sourcingChannel),
          ],
        ),
        const SizedBox(height: 16),
        if (hasPhone)
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => ClientContactActions.launchCall(client.phone),
                  icon: const Icon(Icons.call_outlined),
                  label: const Text('Llamar'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () =>
                      ClientContactActions.launchWhatsApp(client.phone),
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('WhatsApp'),
                ),
              ),
            ],
          ),
        const SizedBox(height: 8),
        _infoTile(theme, Icons.badge_outlined, 'Documento', client.identityDocument),
        if (client.birthDate != null)
          _infoTile(theme, Icons.cake_outlined, 'Fecha de nacimiento',
              formatDateOnly(client.birthDate!)),
        _infoTile(theme, Icons.phone_outlined, 'Teléfono', client.phone),
        _infoTile(theme, Icons.phone_android_outlined, 'Teléfono fijo',
            client.landlinePhone),
        _infoTile(theme, Icons.mail_outline, 'Correo', client.email),
        _infoTile(theme, Icons.privacy_tip_outlined, 'Permite envíos por correo',
            client.allowEmail ? 'Sí' : 'No'),
        _infoTile(theme, Icons.location_city_outlined, 'Ciudad', client.city),
        _infoTile(theme, Icons.location_on_outlined, 'Dirección', client.address),
        _infoTile(theme, Icons.sticky_note_2_outlined, 'Observaciones',
            client.observations),
        _infoTile(theme, Icons.event_outlined, 'Fecha de registro',
            formatDateTimeLocal(client.createdAt)),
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
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _infoTile(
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
            Icon(
              Icons.error_outline,
              size: 48,
              color: theme.colorScheme.error,
            ),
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