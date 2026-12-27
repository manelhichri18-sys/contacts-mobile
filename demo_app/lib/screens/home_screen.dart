import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/contact.dart';
import '../providers/contacts_model.dart';
import '../services/csv_service.dart';
import '../theme/app_theme.dart';
import '../widgets/contact_card.dart';
import 'add_contact_screen.dart';
import 'contact_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ContactsModel>().loadContacts();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openAddOrEdit({Contact? contact}) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (BuildContext context) => AddContactScreen(contact: contact),
      ),
    );
  }

  Future<void> _openDetail(Contact contact) async {
    if (contact.id == null) {
      return;
    }
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            ContactDetailScreen(contactId: contact.id!),
      ),
    );
  }

  Future<void> _confirmDelete(Contact contact) async {
    if (contact.id == null) {
      return;
    }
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

    if (confirmed == true && mounted) {
      try {
        await context.read<ContactsModel>().deleteContact(contact.id!);
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(error.toString())));
        }
      }
    }
  }

  Future<void> _toggleMode(ContactsModel model) async {
    final DataSourceMode next = model.mode == DataSourceMode.rest
        ? DataSourceMode.sqlite
        : DataSourceMode.rest;
    if (next == DataSourceMode.rest && !model.isAuthenticated) {
      await model.setMode(DataSourceMode.rest, reload: false);
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/login',
          (Route<dynamic> route) => false,
        );
      }
      return;
    }
    await model.setMode(next);
  }

  Future<void> _logout(ContactsModel model) async {
    await model.logout();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
        (Route<dynamic> route) => false,
      );
    }
  }

  Future<void> _exportCsv(ContactsModel model) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (model.contacts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.exportCsvEmpty)),
      );
      return;
    }
    try {
      final String? path = await CsvService.exportContacts(model.contacts);
      if (path != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.exportCsvSuccess(path))),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.csvError(error.toString()))),
        );
      }
    }
  }

  Future<void> _importCsv(ContactsModel model) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    try {
      final List<Contact>? imported = await CsvService.importContacts();
      if (imported == null || !mounted) {
        return;
      }
      if (imported.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.importCsvEmpty)),
        );
        return;
      }
      final int added = await model.addContactsBatch(imported);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              added > 0 ? l10n.importCsvSuccess(added) : l10n.importCsvEmpty,
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.csvError(error.toString()))),
        );
      }
    }
  }

  Future<void> _syncWithServer(ContactsModel model) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    try {
      await model.syncWithServer();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.syncSuccess)),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }

  String _sortLabel(AppLocalizations l10n, SortOrder order) {
    switch (order) {
      case SortOrder.nameAsc:
        return l10n.sortByNameAsc;
      case SortOrder.nameDesc:
        return l10n.sortByNameDesc;
      case SortOrder.dateAsc:
        return l10n.sortByDateAsc;
      case SortOrder.dateDesc:
        return l10n.sortByDateDesc;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ContactsModel model = context.watch<ContactsModel>();
    final List<Contact> contacts = model.contacts;
    final bool needsLogin =
        model.mode == DataSourceMode.rest &&
        model.errorMessage == 'AUTH_REQUIRED';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.languageTooltip,
            onPressed: model.toggleLocale,
            icon: const Icon(Icons.language),
          ),
          IconButton(
            tooltip: model.mode == DataSourceMode.rest
                ? l10n.switchToSqlite
                : l10n.switchToRest,
            onPressed: () => _toggleMode(model),
            icon: Icon(
              model.mode == DataSourceMode.rest
                  ? Icons.cloud_done_outlined
                  : Icons.storage_outlined,
            ),
          ),
          IconButton(
            tooltip: l10n.refreshTooltip,
            onPressed: model.loadContacts,
            icon: const Icon(Icons.refresh),
          ),
          PopupMenuButton<String>(
            tooltip: l10n.csvTooltip,
            icon: const Icon(Icons.more_vert),
            onSelected: (String value) {
              if (value == 'export') {
                _exportCsv(model);
              } else if (value == 'import') {
                _importCsv(model);
              } else if (value == 'sync') {
                _syncWithServer(model);
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'export',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.file_download_outlined),
                  title: Text(l10n.exportCsv),
                ),
              ),
              PopupMenuItem<String>(
                value: 'import',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.file_upload_outlined),
                  title: Text(l10n.importCsv),
                ),
              ),
              if (model.isAuthenticated)
                PopupMenuItem<String>(
                  value: 'sync',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.sync),
                    title: Text(l10n.syncButton),
                  ),
                ),
            ],
          ),
          IconButton(
            tooltip: l10n.logoutTooltip,
            onPressed: () => _logout(model),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Container(
        decoration: AppTheme.backgroundDecoration,
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: model.loadContacts,
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: <Widget>[
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                l10n.homeHeadline,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 10,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: <Widget>[
                                  Text(
                                    l10n.contactsCount(model.totalCount),
                                    style: const TextStyle(
                                      color: AppPalette.principalClair,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.14,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      model.mode == DataSourceMode.rest
                                          ? l10n.modeRestLabel
                                          : l10n.modeSqliteLabel,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _searchController,
                                onChanged: model.setSearchQuery,
                                style: const TextStyle(color: AppPalette.texte),
                                decoration: InputDecoration(
                                  hintText: l10n.searchHint,
                                  hintStyle: const TextStyle(
                                    color: AppPalette.texteDoux,
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    color: AppPalette.principal,
                                  ),
                                  filled: true,
                                  fillColor: AppPalette.menthe,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: <Widget>[
                                  ChoiceChip(
                                    label: Text(l10n.allContactsFilter),
                                    selected: !model.favoritesOnly,
                                    onSelected: (_) =>
                                        model.setFavoritesOnly(false),
                                  ),
                                  ChoiceChip(
                                    label: Text(l10n.favoritesOnly),
                                    selected: model.favoritesOnly,
                                    onSelected: (_) =>
                                        model.setFavoritesOnly(true),
                                  ),
                                  Semantics(
                                    label: l10n.sortTooltip,
                                    button: true,
                                    child: PopupMenuButton<SortOrder>(
                                      tooltip: l10n.sortTooltip,
                                      initialValue: model.sortOrder,
                                      onSelected: model.setSortOrder,
                                      itemBuilder: (BuildContext context) =>
                                          <PopupMenuEntry<SortOrder>>[
                                            PopupMenuItem<SortOrder>(
                                              value: SortOrder.dateDesc,
                                              child: Text(l10n.sortByDateDesc),
                                            ),
                                            PopupMenuItem<SortOrder>(
                                              value: SortOrder.dateAsc,
                                              child: Text(l10n.sortByDateAsc),
                                            ),
                                            PopupMenuItem<SortOrder>(
                                              value: SortOrder.nameAsc,
                                              child: Text(l10n.sortByNameAsc),
                                            ),
                                            PopupMenuItem<SortOrder>(
                                              value: SortOrder.nameDesc,
                                              child: Text(l10n.sortByNameDesc),
                                            ),
                                          ],
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.16,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            const Icon(
                                              Icons.sort,
                                              size: 16,
                                              color: Colors.white,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              _sortLabel(l10n, model.sortOrder),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (model.isOfflineFallback) ...<Widget>[
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.shade100,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: <Widget>[
                                      Text(
                                        l10n.offlineCachedBanner,
                                        style: const TextStyle(
                                          color: AppPalette.texte,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      TextButton.icon(
                                        onPressed: () => _syncWithServer(model),
                                        icon: const Icon(Icons.sync, size: 18),
                                        label: Text(l10n.syncButton),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ),
                      if (model.isLoading)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppPalette.principalClair,
                            ),
                          ),
                        )
                      else if (model.errorMessage != null)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    needsLogin
                                        ? l10n.authRequiredMessage
                                        : model.errorMessage!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  const SizedBox(height: 14),
                                  ElevatedButton(
                                    onPressed: needsLogin
                                        ? () => Navigator.pushReplacementNamed(
                                            context,
                                            '/login',
                                          )
                                        : model.loadContacts,
                                    child: Text(
                                      needsLogin
                                          ? l10n.loginButton
                                          : l10n.refreshTooltip,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else if (contacts.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 108),
                            child: _emptyState(
                              l10n: l10n,
                              hasContacts: model.totalCount > 0,
                              onAdd: () => _openAddOrEdit(),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 108),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (BuildContext context, int index) {
                                if (index.isOdd) {
                                  return const SizedBox(height: 12);
                                }
                                final Contact contact = contacts[index ~/ 2];
                                return ContactCard(
                                  contact: contact,
                                  onTap: () => _openDetail(contact),
                                  onToggleFavorite: () =>
                                      model.toggleFavorite(contact),
                                  onEdit: () =>
                                      _openAddOrEdit(contact: contact),
                                  onDelete: () => _confirmDelete(contact),
                                );
                              },
                              childCount: contacts.isEmpty
                                  ? 0
                                  : contacts.length * 2 - 1,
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
      floatingActionButton: model.errorMessage == null
          ? FloatingActionButton.extended(
              onPressed: () => _openAddOrEdit(),
              backgroundColor: AppPalette.principal,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.person_add_alt_1),
              label: Text(l10n.addContact),
            )
          : null,
    );
  }

  Widget _emptyState({
    required AppLocalizations l10n,
    required bool hasContacts,
    required VoidCallback onAdd,
  }) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              hasContacts ? Icons.search_off : Icons.groups_2_outlined,
              size: 48,
              color: AppPalette.principal,
            ),
            const SizedBox(height: 12),
            Text(
              hasContacts
                  ? l10n.noSearchResultsTitle
                  : l10n.emptyContactsTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppPalette.texte,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasContacts
                  ? l10n.noSearchResultsSubtitle
                  : l10n.emptyContactsSubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppPalette.texteDoux),
            ),
            if (!hasContacts) ...<Widget>[
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add, color: AppPalette.principal),
                label: Text(
                  l10n.createFirstContact,
                  style: const TextStyle(color: AppPalette.principal),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
