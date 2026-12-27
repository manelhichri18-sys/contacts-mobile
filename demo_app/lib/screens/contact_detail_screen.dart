import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../models/contact.dart';
import '../providers/contacts_model.dart';
import '../theme/app_theme.dart';
import 'add_contact_screen.dart';

class ContactDetailScreen extends StatelessWidget {
  const ContactDetailScreen({super.key, required this.contactId});

  final int contactId;

  Future<void> _confirmDelete(
    BuildContext context,
    ContactsModel model,
    Contact contact,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            l10n.deleteContactTitle,
            style: const TextStyle(color: AppPalette.texte),
          ),
          content: Text(
            l10n.deleteContactConfirm(contact.name),
            style: const TextStyle(color: AppPalette.texteDoux),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancelButton),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                l10n.deleteButton,
                style: const TextStyle(color: AppPalette.accent),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await model.deleteContact(contactId);
      if (context.mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ContactsModel model = context.watch<ContactsModel>();
    final Contact? contact = model.findById(contactId);

    if (contact == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.contactDetails)),
        body: Container(
          decoration: AppTheme.backgroundDecoration,
          child: Center(
            child: Text(
              l10n.noSearchResultsTitle,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.contactDetails),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.favoriteTooltip,
            onPressed: () => model.toggleFavorite(contact),
            icon: Icon(
              contact.isFavorite ? Icons.star : Icons.star_border,
              color: contact.isFavorite ? AppPalette.favori : Colors.white,
            ),
          ),
          IconButton(
            tooltip: l10n.editButton,
            onPressed: () {
              Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (BuildContext context) =>
                      AddContactScreen(contact: contact),
                ),
              );
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: l10n.deleteButton,
            onPressed: () => _confirmDelete(context, model, contact),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Container(
        decoration: AppTheme.backgroundDecoration,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: AppTheme.cardDecoration,
                  child: Column(
                    children: <Widget>[
                      Semantics(
                        label: l10n.avatarLabel(contact.name),
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: AppPalette.menthe,
                          child: Text(
                            contact.initials,
                            style: const TextStyle(
                              color: AppPalette.principal,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        contact.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppPalette.texte,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (contact.company.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(
                          contact.company,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppPalette.principal,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      _infoTile(
                        Icons.email_outlined,
                        l10n.emailSection,
                        contact.email,
                      ),
                      _infoTile(
                        Icons.phone_outlined,
                        l10n.phoneSection,
                        contact.phone.isEmpty ? l10n.noPhone : contact.phone,
                      ),
                      _infoTile(
                        Icons.business_outlined,
                        l10n.companySection,
                        contact.company.isEmpty
                            ? l10n.noCompany
                            : contact.company,
                      ),
                      _infoTile(
                        Icons.notes_outlined,
                        l10n.notesSection,
                        contact.notes.isEmpty ? l10n.noNotes : contact.notes,
                      ),
                      // ── Call / SMS quick-action buttons ──────────────────
                      if (contact.phone.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 12),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Semantics(
                                label: l10n.callContactLabel(contact.name),
                                child: OutlinedButton.icon(
                                  onPressed: () => _launch('tel:${contact.phone}', context),
                                  icon: const Icon(Icons.call_outlined, color: AppPalette.principal),
                                  label: Text(l10n.callButton),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Semantics(
                                label: l10n.smsContactLabel(contact.name),
                                child: OutlinedButton.icon(
                                  onPressed: () => _launch('sms:${contact.phone}', context),
                                  icon: const Icon(Icons.sms_outlined, color: AppPalette.principal),
                                  label: Text(l10n.smsButton),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.push<void>(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (BuildContext context) =>
                                        AddContactScreen(contact: contact),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.edit_outlined),
                              label: Text(l10n.editButton),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  _confirmDelete(context, model, contact),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppPalette.accent,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.delete_outline),
                              label: Text(l10n.deleteButton),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Launches a [uri] (tel:, sms:, mailto:). Shows a snackbar on failure.
  Future<void> _launch(String uri, BuildContext context) async {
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

  Widget _infoTile(IconData icon, String label, String value) {
    return Semantics(
      label: '$label : $value',
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: AppPalette.principal),
          title: Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppPalette.texteDoux),
          ),
          subtitle: Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              color: AppPalette.texte,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
