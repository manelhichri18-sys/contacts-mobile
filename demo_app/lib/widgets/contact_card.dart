import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../models/contact.dart';
import '../theme/app_theme.dart';

class ContactCard extends StatelessWidget {
  const ContactCard({
    super.key,
    required this.contact,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onEdit,
    required this.onDelete,
  });

  final Contact contact;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  Future<void> _launchAction(String uri, BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final Uri parsed = Uri.parse(uri);
    if (!await canLaunchUrl(parsed)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.launchUrlError(uri))),
        );
      }
      return;
    }
    await launchUrl(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Semantics(
      label: '${contact.name}'
          '${contact.company.isNotEmpty ? ", ${contact.company}" : ""}'
          '${contact.isFavorite ? ", ${l10n.favoriteTooltip}" : ""}',
      button: false,
      child: Card(
        color: Colors.white.withValues(alpha: 0.97),
        elevation: 3,
        shadowColor: const Color(0x1E2F3E46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                ExcludeSemantics(
                  child: CircleAvatar(
                    radius: 25,
                    backgroundColor: AppPalette.menthe,
                    child: Text(
                      contact.initials,
                      style: const TextStyle(
                        color: AppPalette.principal,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        contact.name,
                        style: const TextStyle(
                          color: AppPalette.texte,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (contact.company.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          contact.company,
                          style: const TextStyle(
                            color: AppPalette.principal,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 2),
                      Text(
                        '${contact.email}'
                        '${contact.phone.isEmpty ? '' : '\n${contact.phone}'}',
                        style: const TextStyle(
                          color: AppPalette.texteDoux,
                          height: 1.4,
                        ),
                      ),
                      if (contact.phone.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 4,
                          children: <Widget>[
                            Semantics(
                              label: l10n.callContactLabel(contact.name),
                              button: true,
                              child: IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: l10n.callButton,
                                onPressed: () =>
                                    _launchAction('tel:${contact.phone}', context),
                                icon: const Icon(
                                  Icons.call_outlined,
                                  size: 20,
                                  color: AppPalette.principal,
                                ),
                              ),
                            ),
                            Semantics(
                              label: l10n.smsContactLabel(contact.name),
                              button: true,
                              child: IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: l10n.smsButton,
                                onPressed: () =>
                                    _launchAction('sms:${contact.phone}', context),
                                icon: const Icon(
                                  Icons.sms_outlined,
                                  size: 20,
                                  color: AppPalette.principal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                Semantics(
                  label: contact.isFavorite
                      ? l10n.favoriteRemoveLabel
                      : l10n.favoriteAddLabel,
                  button: true,
                  child: IconButton(
                    tooltip: l10n.favoriteTooltip,
                    onPressed: onToggleFavorite,
                    icon: Icon(
                      contact.isFavorite ? Icons.star : Icons.star_border,
                      color: contact.isFavorite
                          ? AppPalette.favori
                          : AppPalette.texteDoux,
                    ),
                  ),
                ),
                Semantics(
                  label: l10n.contactActionsTooltip,
                  button: true,
                  child: PopupMenuButton<String>(
                    tooltip: l10n.contactActionsTooltip,
                    icon: const Icon(Icons.more_vert, color: AppPalette.texteDoux),
                    onSelected: (String action) {
                      if (action == 'edit') {
                        onEdit();
                      } else if (action == 'delete') {
                        onDelete();
                      }
                    },
                    itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.edit_outlined),
                          title: Text(l10n.editButton),
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.delete_outline,
                            color: AppPalette.accent,
                          ),
                          title: Text(l10n.deleteButton),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
