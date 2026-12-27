import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/contact.dart';
import '../providers/contacts_model.dart';
import '../theme/app_theme.dart';

class AddContactScreen extends StatefulWidget {
  const AddContactScreen({super.key, this.contact});

  final Contact? contact;

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController = TextEditingController(
    text: widget.contact?.name ?? '',
  );
  late final TextEditingController _emailController = TextEditingController(
    text: widget.contact?.email ?? '',
  );
  late final TextEditingController _phoneController = TextEditingController(
    text: widget.contact?.phone ?? '',
  );
  late final TextEditingController _companyController = TextEditingController(
    text: widget.contact?.company ?? '',
  );
  late final TextEditingController _notesController = TextEditingController(
    text: widget.contact?.notes ?? '',
  );
  late bool _isFavorite = widget.contact?.isFavorite ?? false;
  bool _isSaving = false;

  bool get _isEditing => widget.contact != null;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _companyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) {
      return;
    }

    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ContactsModel model = context.read<ContactsModel>();
    final String email = _emailController.text.trim();
    if (model.hasDuplicateEmail(email, excludeId: widget.contact?.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.duplicateContactError)),
      );
      return;
    }

    setState(() => _isSaving = true);
    final Contact payload = Contact(
      id: widget.contact?.id,
      name: _nameController.text.trim(),
      email: email,
      phone: _phoneController.text.trim(),
      company: _companyController.text.trim(),
      notes: _notesController.text.trim(),
      isFavorite: _isFavorite,
    );

    try {
      if (_isEditing) {
        await model.updateContact(payload);
      } else {
        await model.addContact(payload);
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editContact : l10n.addContact),
      ),
      body: Container(
        decoration: AppTheme.backgroundDecoration,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: AppTheme.cardDecoration,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        TextFormField(
                          controller: _nameController,
                          style: const TextStyle(color: AppPalette.texte),
                          decoration: AppTheme.inputDecoration(
                            l10n.fullNameLabel,
                            Icons.person_outline,
                          ),
                          validator: (String? value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.requiredFieldError;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: AppPalette.texte),
                          decoration: AppTheme.inputDecoration(
                            l10n.emailLabel,
                            Icons.email_outlined,
                          ),
                          validator: (String? value) {
                            final String text = value?.trim() ?? '';
                            if (text.isEmpty) {
                              return l10n.requiredFieldError;
                            }
                            if (!text.contains('@')) {
                              return l10n.invalidEmailError;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          style: const TextStyle(color: AppPalette.texte),
                          decoration: AppTheme.inputDecoration(
                            l10n.phoneLabel,
                            Icons.phone_outlined,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Material(
                          type: MaterialType.transparency,
                          child: SwitchListTile(
                            value: _isFavorite,
                            activeThumbColor: AppPalette.principal,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              l10n.favoriteLabel,
                              style: const TextStyle(color: AppPalette.texte),
                            ),
                            onChanged: (bool value) =>
                                setState(() => _isFavorite = value),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _save,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppPalette.principal,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: _isSaving
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _isEditing
                                        ? l10n.saveButton
                                        : l10n.createButton,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
