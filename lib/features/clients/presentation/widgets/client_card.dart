import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/models/client.dart';
import '../utils/client_formatters.dart';
import 'client_contact_actions.dart';

/// Tarjeta de un cliente en la vista de lista.
///
/// Muestra únicamente información disponible en la respuesta real:
/// nombre completo, dirección, tipo, fecha de registro y contacto.
class ClientCard extends StatelessWidget {
  const ClientCard({super.key, required this.client, required this.onTap});

  final Client client;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final callUri = ClientContactActions.callUri(client.phone);
    final whatsAppUri = ClientContactActions.whatsAppUri(client.phone);
    final contactLine = _contactLine(theme);

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        client.fullName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (client.address?.isNotEmpty == true) ...[
                        const SizedBox(height: 6),
                        _infoLine(
                          Icons.location_on_outlined,
                          client.address!,
                          theme,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (client.clientType != null)
                            _TypeTag(label: client.clientType!),
                          Text(
                            'Registrado: ${formatDateTimeLocal(client.createdAt)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      if (contactLine != null) ...[
                        const SizedBox(height: 6),
                        _infoLine(_contactIcon, contactLine, theme),
                      ],
                    ],
                  ),
                ),
                if (callUri != null || whatsAppUri != null)
                  Column(
                    children: [
                      if (callUri != null)
                        IconButton(
                          tooltip: 'Llamar',
                          icon: const Icon(Icons.call_outlined),
                          color: AppColors.secondary,
                          onPressed: () =>
                              ClientContactActions.launchCall(client.phone),
                        ),
                      if (whatsAppUri != null)
                        IconButton(
                          tooltip: 'WhatsApp',
                          icon: const Icon(Icons.chat_outlined),
                          color: AppColors.secondary,
                          onPressed: () =>
                              ClientContactActions.launchWhatsApp(client.phone),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData get _contactIcon => client.phone?.trim().isNotEmpty == true
      ? Icons.phone_outlined
      : Icons.mail_outline;

  String? _contactLine(ThemeData theme) {
    final phone = client.phone?.trim() ?? '';
    if (phone.isNotEmpty) {
      return phone;
    }
    final email = client.email?.trim() ?? '';
    return email.isEmpty ? null : email;
  }

  Widget _infoLine(IconData icon, String text, ThemeData theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Etiqueta pequeña con el tipo de cliente.
class _TypeTag extends StatelessWidget {
  const _TypeTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}