import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';

import 'package:share_plus/share_plus.dart';
import 'package:zerotrust_contacts/app/contact_sorting.dart';
import 'package:zerotrust_contacts/birthdays/birthday_reminders.dart';
import 'package:zerotrust_contacts/birthdays/birthdays_page.dart';
import 'package:zerotrust_contacts/linked/linked_apps.dart';
import 'package:zerotrust_contacts/sharing/shared_book_pages.dart';
import 'package:zerotrust_contacts/sharing/shared_books.dart';
import 'package:zt_sharing_ui/zt_sharing_ui.dart';
import 'package:zerotrust_contacts/timeline/keep_in_touch.dart';
import 'package:zerotrust_contacts/timeline/person_activity.dart';
import 'package:zerotrust_contacts/app/providers.dart';
import 'package:zerotrust_contacts/app/text_direction.dart';
import 'package:zerotrust_contacts/widgets/alphabet_index.dart';
import 'package:zerotrust_contacts/integrations/device_contacts_service.dart';
import 'package:zerotrust_contacts/legacy/legacy_import_banner.dart';
import 'package:zerotrust_contacts/pages/contact_detail_page.dart';
import 'package:zerotrust_contacts/pages/create_contact_page.dart';
import 'package:zerotrust_contacts/pages/duplicate_review_page.dart';
import 'package:zerotrust_contacts/services/duplicate_dismissals.dart';
import 'package:zerotrust_contacts/import/contact_import_planner.dart';
import 'package:zerotrust_contacts/pages/import_contacts_page.dart';
import 'package:zerotrust_contacts/pages/labels_page.dart';
import 'package:zerotrust_contacts/pages/qr_scan_page.dart';
import 'package:zerotrust_contacts/pages/settings_page.dart';
import 'package:zerotrust_contacts/pages/pick_for_keyboard_page.dart';
import 'package:zerotrust_contacts/pages/trash_page.dart';
import 'package:zerotrust_contacts/scan/card_scanner.dart';
import 'package:zerotrust_contacts/models/vault_contact.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_contacts/services/vault_repository.dart';
import 'package:zerotrust_contacts/widgets/contact_avatar.dart';
import 'package:zerotrust_contacts/widgets/compact_button_style.dart';
import 'package:zerotrust_contacts/l10n/l10n.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final DeviceContactsService _deviceContactsService = DeviceContactsService();
  late final VaultRepository _vaultRepository = requireRepository(ref);
  StreamSubscription<Set<String>>? _storeChanges;
  Timer? _reloadDebounce;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  int _tabIndex = 0;
  bool _loading = true;
  bool _permissionDenied = false;
  String? _error;

  String _query = '';
  String _sourceFilter = 'all';
  String _activeLabelFilter = '';
  ContactSortMode _sortMode = ContactSortMode.alphabetical;
  static const String _sortKey = 'contacts_list_sort';

  /// Saved contacts ticked in the list (long-press to start).
  final Set<String> _selected = <String>{};
  bool _bulkBusy = false;

  static const double _rowExtent = 72;
  final ScrollController _listScroll = ScrollController();
  final GlobalKey _listHeaderKey = GlobalKey();
  double _listHeaderHeight = 0;
  StreamSubscription<VaultContact>? _openedContactSubscription;
  StreamSubscription<void>? _incomingSubscription;
  StreamSubscription<String>? _reminderTaps;
  ProviderSubscription<Object?>? _phoneCalls;
  ProviderSubscription<Object?>? _goals;
  bool _handlingIncoming = false;

  /// Width from which the list and the open contact sit side by side
  /// (Material's "expanded" size: tablets, unfolded foldables).
  static const double twoPaneWidth = 840;

  /// Width from which the tabs move to a rail on the side.
  static const double railWidth = 600;

  bool get _twoPane => MediaQuery.sizeOf(context).width >= twoPaneWidth;

  /// The contact open in the side pane, on wide screens.
  String? _paneContactId;
  final GlobalKey<NavigatorState> _paneNavigator = GlobalKey<NavigatorState>();

  List<VaultContact> _savedContacts = <VaultContact>[];
  List<VaultContact> _deviceContacts = <VaultContact>[];
  List<ContactDuplicateGroup> _duplicateGroups = <ContactDuplicateGroup>[];
  ContactHealthSummary _healthSummary = ContactHealthSummary(
    upcomingBirthdays: <VaultContact>[],
    staleContacts: <VaultContact>[],
    missingPhoneContacts: <VaultContact>[],
  );
  Map<String, int> _labelCounts = <String, int>{};

  List<VaultContact> get _allContacts => <VaultContact>[
        ..._savedContacts,
        ..._deviceContacts,
      ];

  List<VaultContact> get _filteredContacts {
    return _vaultRepository.filterAndSortContacts(
      contacts: _allContacts,
      query: _query,
      sourceFilter: _sourceFilter,
      sortMode: _sortMode,
      labelFilter: _activeLabelFilter.isEmpty ? null : _activeLabelFilter,
    );
  }

  List<VaultContact> get _highlightPinned {
    final List<VaultContact> items = _savedContacts
        .where((VaultContact contact) => contact.isPinned)
        .toList();
    _vaultRepository.sortContactsInPlace(items, ContactSortMode.recent);
    return items;
  }

  List<VaultContact> get _highlightFavorites {
    final List<VaultContact> items = _savedContacts
        .where((VaultContact contact) => contact.isFavorite)
        .toList();
    _vaultRepository.sortContactsInPlace(items, ContactSortMode.alphabetical);
    return items;
  }

  List<VaultContact> get _highlightFrequent {
    final List<VaultContact> items = _savedContacts
        .where((VaultContact contact) => contact.interactionCount > 0)
        .toList()
      ..sort((VaultContact a, VaultContact b) =>
          b.interactionCount.compareTo(a.interactionCount));
    return items.take(20).toList();
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _query = _searchController.text.trim().toLowerCase();
      });
    });
    _openedContactSubscription =
        _deviceContactsService.openedContacts.listen(_handleOpenedContact);
    _incomingSubscription =
        _deviceContactsService.incoming.listen((_) => _consumeIncoming());
    // Edits here and on other devices (synced live) refresh the list.
    _storeChanges = _vaultRepository.changes.listen((_) {
      _reloadDebounce?.cancel();
      _reloadDebounce = Timer(const Duration(milliseconds: 300), () {
        if (mounted) _loadContacts(quiet: true);
      });
    });
    // Calls made in ZT Phone move keep-in-touch reminders on (C-3).
    // and so do new or changed goals.
    void resync(Object? _, Object? _) {
      if (!_loading) {
        unawaited(syncBirthdays(ref, _savedContacts).catchError((Object _) {}));
      }
    }

    _phoneCalls = ref.listenManual(linkedItemsProvider(LinkedApp.phone), resync);
    _goals = ref.listenManual(keepInTouchGoalsProvider, resync);
    // A tapped birthday reminder opens that contact (once unlocked).
    _reminderTaps =
        ref.read(birthdayNotifierProvider).taps.listen(_openContactById);
    _loadContacts();
    _loadSortMode();
  }

  /// A reminder tapped while the contacts were still loading (the app was
  /// launched by it): opened once they have.
  String? _pendingReminderId;

  Future<void> _openContactById(String id) async {
    if (_loading) {
      _pendingReminderId = id;
      return;
    }
    for (final VaultContact contact in _savedContacts) {
      if (contact.id == id) {
        if (mounted) await _openContact(contact);
        return;
      }
    }
  }

  /// Opens what a home screen shortcut (C22) or the birthdays widget asked
  /// for, once the vault is unlocked.
  Future<void> _openTarget(String target) async {
    switch (target) {
      case BirthdaysPage.openTarget:
        await _openBirthdays();
      case 'new_contact':
        await _createContact();
      case 'search':
        _selectTab(0);
        _searchFocus.requestFocus();
      case 'scan_card':
        if (ref.read(cardScannerProvider).isSupported) {
          final VaultContact? saved = await scanBusinessCard(context, ref);
          if (saved != null && mounted) await _loadContacts(quiet: true);
        }
      case 'scan_qr':
        if (QrScanPage.isSupported &&
            await QrScanPage.scanAndImport(context) &&
            mounted) {
          await _loadContacts(quiet: true);
        }
    }
  }

  Future<void> _openBirthdays() async {
    await Navigator.of(context).push<void>(MaterialPageRoute<void>(
      builder: (_) => BirthdaysPage(contacts: _savedContacts),
    ));
  }

  Future<void> _loadSortMode() async {
    try {
      final String? saved =
          await ref.read(ztPreferencesStoreProvider).read(_sortKey);
      final ContactSortMode? mode = ContactSortMode.values
          .where((ContactSortMode m) => m.name == saved)
          .firstOrNull;
      if (mode != null && mounted) {
        setState(() => _sortMode = mode);
      }
    } on Object {
      // No saved choice: A to Z.
    }
  }

  void _setSortMode(ContactSortMode mode) {
    setState(() => _sortMode = mode);
    ref
        .read(ztPreferencesStoreProvider)
        .write(_sortKey, mode.name)
        .catchError((Object _) {});
  }

  bool _askedPermission = false;

  Future<void> _loadContacts({bool quiet = false}) async {
    if (!quiet) {
      setState(() {
        _loading = true;
        _error = null;
        _permissionDenied = false;
      });
    }

    try {
      final List<VaultContact> saved =
          await _vaultRepository.loadSavedContacts();
      // The permission prompt covers the app: don't auto-lock under it.
      final bool permissionGranted = _askedPermission && quiet
          ? !_permissionDenied
          : await ref
              .read(vaultControllerProvider.notifier)
              .whileShowingSystemUi(_deviceContactsService.requestPermission);
      _askedPermission = true;
      List<VaultContact> deviceContacts = <VaultContact>[];

      if (permissionGranted) {
        final List<DeviceContact> loaded =
            await _deviceContactsService.loadContacts();
        deviceContacts = loaded.map((DeviceContact item) {
          return VaultContact.fromLegacyPayload(<String, dynamic>{
            'id': 'device_${item.id}',
            'displayName': item.name,
            'firstName': item.name,
            'phones': <String>[item.phone],
            'source': item.source,
            'createdAt': DateTime.now().toUtc().toIso8601String(),
            'updatedAt': DateTime.now().toUtc().toIso8601String(),
          });
        }).toList();
      } else {
        _permissionDenied = true;
      }

      final List<ContactDuplicateGroup> duplicates =
          DuplicateDismissals.visible(
        await _vaultRepository.findDuplicateGroups(saved),
        await _dismissals.load(),
      );
      final ContactHealthSummary health =
          _vaultRepository.buildHealthSummary(saved);
      final Map<String, int> labelCounts = _vaultRepository.labelCounts(saved);

      if (!mounted) {
        return;
      }
      setState(() {
        _savedContacts = saved;
        _selected.retainAll(saved.map((VaultContact c) => c.id));
        _deviceContacts = deviceContacts;
        _duplicateGroups = duplicates;
        _healthSummary = health;
        _labelCounts = labelCounts;
        _loading = false;
      });
      // Reminders and the birthdays widget follow every change (C6, W8).
      unawaited(syncBirthdays(ref, saved).catchError((Object _) {}));
      final String? reminder = _pendingReminderId;
      _pendingReminderId = null;
      if (reminder != null) await _openContactById(reminder);
      await _consumePendingOpenedContact();
      await _consumeIncoming();
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _consumePendingOpenedContact() async {
    final VaultContact? contact =
        await _deviceContactsService.consumePendingOpenedContact();
    if (contact == null || !mounted) {
      return;
    }
    await _handleOpenedContact(contact);
  }

  /// Handles what another app handed over: a .vcf file to import, or a
  /// contact to save. Only reached once the vault is unlocked.
  Future<void> _consumeIncoming() async {
    if (_handlingIncoming || !mounted) {
      return;
    }
    _handlingIncoming = true;
    try {
      final IncomingRequest? request =
          await _deviceContactsService.consumePendingIncoming();
      if (request == null || !mounted) {
        return;
      }
      final NavigatorState navigator = Navigator.of(context);
      switch (request) {
        case IncomingOpenPage(:final String target):
          await _openTarget(target);
        case IncomingJoinLink(:final String link):
          if (ref.read(ztLocalVaultOpenProvider)) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(ZtL10n.of(context).errNeedsAccount)));
          } else {
            await joinSharedBook(context, initialLink: link);
          }
        case IncomingTextPick():
          final String? picked = await navigator.push<String>(
            MaterialPageRoute<String>(
              builder: (_) => PickForKeyboardPage(
                contacts: _allContacts,
                loadPhoneDetails:
                    _deviceContactsService.loadDeviceContactDetails,
              ),
            ),
          );
          await _deviceContactsService.finishTextPick(picked);
        case IncomingVCard(:final String text, :final String name):
          await navigator.push<bool>(MaterialPageRoute<bool>(
            builder: (_) => ImportContactsPage(fileText: text, fileName: name),
          ));
        case IncomingNewContact(:final VaultContact contact):
          VaultContact? target;
          if (request.allowExisting && _savedContacts.isNotEmpty) {
            final bool? addToExisting = await showDialog<bool>(
              context: context,
              builder: (BuildContext ctx) => SimpleDialog(
                title: Text(context.l10n.saveName(contact.displayName)),
                children: [
                  SimpleDialogOption(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: ListTile(
                      leading: Icon(Icons.person_add_alt),
                      title: Text(context.l10n.createANewContact),
                    ),
                  ),
                  SimpleDialogOption(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: ListTile(
                      leading: Icon(Icons.group_add_outlined),
                      title: Text(context.l10n.addToAContactI),
                    ),
                  ),
                ],
              ),
            );
            if (addToExisting == null || !mounted) {
              return;
            }
            if (addToExisting) {
              target = await _pickSavedContact();
              if (target == null || !mounted) {
                return;
              }
            }
          }
          await navigator.push<VaultContact>(MaterialPageRoute<VaultContact>(
            builder: (_) => target == null
                ? CreateContactPage(
                    prefill: contact,
                    createActivity: 'contact_saved_from_another_app',
                  )
                : CreateContactPage(
                    existing:
                        const ContactImportPlanner().merge(target, contact),
                  ),
          ));
      }
      if (mounted) {
        await _loadContacts(quiet: true);
      }
    } on Object {
      // Nothing usable was handed over.
    } finally {
      _handlingIncoming = false;
    }
  }

  /// Lets the user pick one of their saved contacts.
  Future<VaultContact?> _pickSavedContact() {
    String query = '';
    return showModalBottomSheet<VaultContact>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext ctx) => StatefulBuilder(
        builder: (BuildContext ctx, StateSetter setSheetState) {
          final List<VaultContact> matches =
              _vaultRepository.filterAndSortContacts(
            contacts: _savedContacts,
            query: query,
            sourceFilter: 'all',
            sortMode: ContactSortMode.alphabetical,
          );
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.7,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: context.l10n.searchYourContacts,
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (String value) =>
                          setSheetState(() => query = value),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: matches.length,
                      itemBuilder: (BuildContext ctx, int i) => ListTile(
                        leading:
                            ContactAvatar(contact: matches[i], radius: 20),
                        title: Text(matches[i].displayName),
                        subtitle: matches[i].phones.isEmpty
                            ? null
                            : Text(matches[i].phones.first),
                        onTap: () => Navigator.of(ctx).pop(matches[i]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleOpenedContact(VaultContact contact) async {
    if (!mounted) {
      return;
    }

    VaultContact resolved = contact;
    for (final VaultContact item in _allContacts) {
      if (item.id == contact.id) {
        resolved = item;
        break;
      }
    }
    await _openContact(resolved);
  }

  Future<void> _openContact(VaultContact contact) async {
    final NavigatorState? pane = _paneNavigator.currentState;
    if (_twoPane && _tabIndex == 0 && pane != null) {
      // Tablet: the contact opens beside the list (C22).
      setState(() => _paneContactId = contact.id);
      final Future<bool?> closed = pane.pushAndRemoveUntil<bool>(
        MaterialPageRoute<bool>(
            builder: (_) => ContactDetailPage(contact: contact)),
        (Route<dynamic> route) => route.isFirst,
      );
      await closed;
      if (mounted && _paneContactId == contact.id) {
        setState(() => _paneContactId = null);
        await _loadContacts(quiet: true);
      }
      return;
    }
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
          builder: (_) => ContactDetailPage(contact: contact)),
    );
    if (mounted) {
      await _loadContacts();
    }
  }

  late final DuplicateDismissals _dismissals =
      DuplicateDismissals(ref.read(ztPreferencesStoreProvider));

  /// Takes [group] out of the list at once, so the list does not wait for
  /// (or jump on) the reload that follows.
  ///
  /// Matched by the ids of its contacts: the list may have been reloaded
  /// (new group objects) while the compare page was open.
  void _hideDuplicateGroup(ContactDuplicateGroup group) {
    final String key = DuplicateDismissals.keyOf(group);
    setState(() {
      _duplicateGroups = _duplicateGroups
          .where((ContactDuplicateGroup g) =>
              DuplicateDismissals.keyOf(g) != key)
          .toList();
    });
  }

  Future<void> _mergeDuplicateGroup(ContactDuplicateGroup group) async {
    _hideDuplicateGroup(group);
    final VaultContact? merged =
        await _vaultRepository.mergeDuplicateContacts(group.contacts);
    if (!mounted) return;
    if (merged != null) {
      _snack(currentL10n.mergedDuplicatesInto(merged.displayName));
    }
    // Quiet: a loading spinner would replace the list and send it back to
    // the top, which hurts in a long list of duplicates.
    await _loadContacts(quiet: true);
  }

  /// "Not a duplicate": the suggestion leaves the list and stays away.
  Future<void> _dismissDuplicateGroup(ContactDuplicateGroup group) async {
    _hideDuplicateGroup(group);
    await _dismissals.dismiss(
      group,
      existingIds: _savedContacts.map((VaultContact c) => c.id).toSet(),
    );
    if (!mounted) return;
    _snack(
      currentL10n.removedFromDuplicates,
      action: SnackBarAction(
        label: currentL10n.undo,
        onPressed: () async {
          await _dismissals.restore(group);
          if (mounted) await _loadContacts(quiet: true);
        },
      ),
    );
  }

  /// The contacts with [ids] as the vault holds them now, in that order;
  /// deleted ones are left out.
  Future<List<VaultContact>> _currentContacts(List<String> ids) async {
    final Map<String, VaultContact> byId = <String, VaultContact>{
      for (final VaultContact c in await _vaultRepository.loadSavedContacts())
        c.id: c,
    };
    return <VaultContact>[
      for (final String id in ids)
        if (byId[id] != null) byId[id]!,
    ];
  }

  /// The cards of the contacts in [group], to compare before deciding.
  Future<void> _reviewDuplicateGroup(ContactDuplicateGroup group) async {
    final DuplicateReviewResult? result = await Navigator.of(context)
        .push<DuplicateReviewResult>(MaterialPageRoute<DuplicateReviewResult>(
      builder: (_) => DuplicateReviewPage(
        group: group,
        loadCurrent: _currentContacts,
      ),
    ));
    if (!mounted) return;
    switch (result) {
      case DuplicateReviewResult.merge:
        await _mergeDuplicateGroup(group);
      case DuplicateReviewResult.notDuplicate:
        await _dismissDuplicateGroup(group);
      case null:
        // A contact may have been edited or deleted from its card.
        await _loadContacts(quiet: true);
    }
  }

  Widget _buildSearchHeader() {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  decoration: InputDecoration(
                    hintText: context.l10n.searchNamePhoneEmailNotes,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                            },
                            icon: const Icon(Icons.close),
                          ),
                    filled: true,
                    fillColor: colorScheme.surfaceContainerHigh,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(26),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: () async {
                  await Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => const ContactsSettingsPage()));
                  if (mounted) {
                    await _loadContacts();
                  }
                },
                tooltip: context.l10n.settings,
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _sourceChip('all', context.l10n.all),
                _sourceChip('saved', context.l10n.srcSaved),
                _sourceChip('account', context.l10n.srcAccount),
                _sourceChip('sim card', context.l10n.srcSim),
                _sourceChip('phone', context.l10n.phoneLabel),
              ],
            ),
          ),
          SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: PopupMenuButton<ContactSortMode>(
              tooltip: context.l10n.sort,
              onSelected: _setSortMode,
              itemBuilder: (BuildContext context) {
                return [
                  PopupMenuItem(
                    value: ContactSortMode.alphabetical,
                    child: Text(context.l10n.firstNameAToZ),
                  ),
                  PopupMenuItem(
                    value: ContactSortMode.lastName,
                    child: Text(context.l10n.lastNameAToZ),
                  ),
                  PopupMenuItem(
                    value: ContactSortMode.recent,
                    child: Text(context.l10n.recentlyChanged),
                  ),
                  PopupMenuItem(
                    value: ContactSortMode.source,
                    child: Text(context.l10n.bySource),
                  ),
                ];
              },
              child: Chip(
                label: Text(_sortLabel(_sortMode)),
                avatar: const Icon(Icons.sort, size: 16),
              ),
            ),
          ),
          if (_activeLabelFilter.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Chip(
                    label: Text(context.l10n.labelFilter(_activeLabelFilter)),
                    onDeleted: () {
                      setState(() {
                        _activeLabelFilter = '';
                      });
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _sourceChip(String value, String label) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: FilterChip(
        selected: _sourceFilter == value,
        label: Text(label),
        onSelected: (_) {
          setState(() {
            _sourceFilter = value;
          });
        },
      ),
    );
  }

  String _sortLabel(ContactSortMode mode) {
    switch (mode) {
      case ContactSortMode.alphabetical:
        return context.l10n.firstName;
      case ContactSortMode.lastName:
        return context.l10n.lastName;
      case ContactSortMode.recent:
        return context.l10n.recent;
      case ContactSortMode.source:
        return context.l10n.source;
    }
  }

  Widget _buildContactTile(
    VaultContact contact, {
    EdgeInsetsGeometry? contentPadding,
  }) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool saved =
        _savedContacts.any((VaultContact item) => item.id == contact.id);
    final bool selected = _selected.contains(contact.id);
    final String name = _sortMode == ContactSortMode.lastName
        ? ContactSorting.sortName(contact, byLastName: true)
        : contact.displayName;
    final bool hasPhone = contact.phones.isNotEmpty;
    return ListTile(
      contentPadding: contentPadding,
      selected: selected || (_twoPane && _paneContactId == contact.id),
      selectedTileColor: colorScheme.secondaryContainer.withValues(alpha: 0.5),
      onTap: () {
        if (_selected.isEmpty) {
          _openContact(contact);
        } else if (saved) {
          _toggleSelected(contact.id);
        }
      },
      onLongPress: saved ? () => _toggleSelected(contact.id) : null,
      leading: selected
          ? CircleAvatar(
              radius: 20,
              backgroundColor: colorScheme.primary,
              child: Icon(Icons.check, color: colorScheme.onPrimary),
            )
          : ContactAvatar(contact: contact, radius: 20),
      title: Row(
        children: [
          // The name reads in its own direction (Hebrew right-to-left,
          // English left-to-right) but starts where the screen starts.
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              // Only as tall as the text: without this it fills the row and
              // the name and number are drawn over each other.
              heightFactor: 1,
              child: Text(
                name,
                textDirection: directionOf(name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (contact.isPinned) const Icon(Icons.push_pin, size: 16),
          if (contact.isFavorite) const Icon(Icons.star, size: 16),
        ],
      ),
      subtitle: Align(
        alignment: AlignmentDirectional.centerStart,
              // Only as tall as the text: without this it fills the row and
              // the name and number are drawn over each other.
              heightFactor: 1,
        child: Text(
          hasPhone ? contact.phones.first : contact.source,
          // A phone number always reads left-to-right.
          textDirection: hasPhone ? TextDirection.ltr : null,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      trailing: saved
          ? null
          : Text(
              contact.source,
              style:
                  TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12),
            ),
    );
  }

  void _toggleSelected(String id) {
    setState(() {
      if (!_selected.remove(id)) {
        _selected.add(id);
      }
    });
  }

  List<VaultContact> get _selectedContacts => _savedContacts
      .where((VaultContact c) => _selected.contains(c.id))
      .toList();

  void _snack(String text, {SnackBarAction? action}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(text),
        action: action,
        // Flutter keeps a snackbar with an action open until it is tapped.
        persist: false,
      ));
  }

  /// Runs one action on the ticked contacts, then clears the ticks.
  Future<void> _bulk(Future<void> Function(List<VaultContact>) action) async {
    final List<VaultContact> contacts = _selectedContacts;
    if (contacts.isEmpty || _bulkBusy) {
      return;
    }
    setState(() => _bulkBusy = true);
    try {
      await action(contacts);
    } on Object catch (error) {
      _snack(currentL10n.thatDidntWork('$error'));
    } finally {
      if (mounted) {
        setState(() => _bulkBusy = false);
        await _loadContacts(quiet: true);
      }
    }
  }

  Future<void> _deleteSelected() => _bulk((List<VaultContact> contacts) async {
        final VaultRepository repo = _vaultRepository;
        final List<String> ids =
            contacts.map((VaultContact c) => c.id).toList();
        final int moved = await repo.deleteSavedContacts(ids);
        if (mounted) setState(_selected.clear);
        _snack(
          currentL10n.nMovedToTrash(moved),
          action: SnackBarAction(
            label: currentL10n.undo,
            onPressed: () async {
              for (final String id in ids) {
                await repo.restoreFromTrash(id);
              }
            },
          ),
        );
      });

  Future<void> _labelSelected() async {
    final TextEditingController controller = TextEditingController();
    final String? label = await showDialog<String>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(context.l10n.addALabel),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DirectionalTextField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: context.l10n.label),
              ),
              if (_labelCounts.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final String existing in _labelCounts.keys.take(12))
                      ActionChip(
                        label: Text(existing),
                        onPressed: () => Navigator.of(ctx).pop(existing),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(context.l10n.add),
          ),
        ],
      ),
    );
    controller.dispose();
    if (label == null || label.isEmpty) {
      return;
    }
    await _bulk((List<VaultContact> contacts) async {
      final int changed = await _vaultRepository.addLabel(
          contacts.map((VaultContact c) => c.id), label);
      if (mounted) setState(_selected.clear);
      _snack(currentL10n.addedLabelTo(changed, label));
    });
  }

  /// Shares the ticked contacts as one .vcf file.
  Future<void> _shareSelected() => _bulk((List<VaultContact> contacts) async {
        final String cards = _vaultRepository.exportVCard(contacts);
        const String name = 'contacts.vcf';
        await ref.read(vaultControllerProvider.notifier).whileShowingSystemUi(
              () => SharePlus.instance.share(ShareParams(
                files: <XFile>[
                  XFile.fromData(Uint8List.fromList(utf8.encode(cards)),
                      mimeType: 'text/x-vcard', name: name),
                ],
                fileNameOverrides: const <String>[name],
              )),
            );
        await _vaultRepository.logActivity('contact_share_vcard',
            details: 'Shared ${contacts.length} contacts as a vCard file');
        if (mounted) setState(_selected.clear);
      });

  Future<void> _mergeSelected() async {
    final List<VaultContact> contacts = _selectedContacts;
    if (contacts.length < 2) {
      return;
    }
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(context.l10n.mergeNIntoOne(contacts.length)),
        content: Text(
          context.l10n.mergeExplained(contacts.map((VaultContact c) => c.displayName).join(', ')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.l10n.merge),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await _bulk((List<VaultContact> contacts) async {
      final VaultContact? merged =
          await _vaultRepository.mergeDuplicateContacts(contacts);
      if (mounted) setState(_selected.clear);
      if (merged != null) {
        _snack(currentL10n.mergedInto(merged.displayName));
      }
    });
  }

  PreferredSizeWidget _buildSelectionBar() {
    final List<String> selectable =
        _filteredContacts.where((VaultContact c) => c.isSavedContact)
            .map((VaultContact c) => c.id)
            .toList();
    final bool all = selectable.every(_selected.contains);
    return AppBar(
      leading: IconButton(
        tooltip: context.l10n.cancelSelection,
        icon: const Icon(Icons.close),
        onPressed: () => setState(_selected.clear),
      ),
      title: Text(context.l10n.nSelected(_selected.length)),
      actions: [
        IconButton(
          tooltip: all ? context.l10n.selectNone : context.l10n.selectAll,
          icon: Icon(all ? Icons.deselect : Icons.select_all),
          onPressed: () => setState(() {
            if (all) {
              _selected.clear();
            } else {
              _selected.addAll(selectable);
            }
          }),
        ),
        IconButton(
          tooltip: context.l10n.addALabel,
          icon: const Icon(Icons.label_outline),
          onPressed: _bulkBusy ? null : _labelSelected,
        ),
        IconButton(
          tooltip: context.l10n.share,
          icon: const Icon(Icons.share_outlined),
          onPressed: _bulkBusy ? null : _shareSelected,
        ),
        if (_selected.length > 1)
          IconButton(
            tooltip: context.l10n.merge,
            icon: const Icon(Icons.merge_type_outlined),
            onPressed: _bulkBusy ? null : _mergeSelected,
          ),
        IconButton(
          tooltip: context.l10n.moveToTrash,
          icon: const Icon(Icons.delete_outline),
          onPressed: _bulkBusy ? null : _deleteSelected,
        ),
      ],
    );
  }

  /// Scrolls the list so the row at [index] is at the top.
  void _jumpToRow(int index) {
    if (!_listScroll.hasClients) {
      return;
    }
    final RenderObject? header =
        _listHeaderKey.currentContext?.findRenderObject();
    if (header is RenderBox && header.hasSize) {
      _listHeaderHeight = header.size.height;
    }
    final ScrollPosition position = _listScroll.position;
    _listScroll.jumpTo(
      (_listHeaderHeight + index * _rowExtent)
          .clamp(position.minScrollExtent, position.maxScrollExtent),
    );
  }

  Future<void> _openGoogleImport() async {
    final bool? imported = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(builder: (_) => const ImportContactsPage()));
    if (imported == true && mounted) {
      await _loadContacts();
    }
  }

  Widget _buildGoogleImportBanner() {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Card(
        color: colorScheme.primaryContainer,
        child: ListTile(
          leading: Icon(Icons.download_outlined,
              color: colorScheme.onPrimaryContainer),
          title: Text(
            defaultTargetPlatform == TargetPlatform.iOS
                ? context.l10n.bringYourIphoneContacts
                : context.l10n.bringYourGoogleContacts,
            style: TextStyle(color: colorScheme.onPrimaryContainer),
          ),
          subtitle: Text(
            context.l10n.importThemIntoYourEncrypted,
            style: TextStyle(color: colorScheme.onPrimaryContainer),
          ),
          trailing: FilledButton(
            style: compactButtonStyle,
            onPressed: _openGoogleImport,
            child: Text(context.l10n.importLabel),
          ),
        ),
      ),
    );
  }

  Widget _buildContactsTab() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text(_error!));
    }

    final List<VaultContact> contacts = _filteredContacts;
    final bool byLastName = _sortMode == ContactSortMode.lastName;
    final bool sectioned =
        byLastName || _sortMode == ContactSortMode.alphabetical;
    // For A to Z sorting: the letter each row is under, and the first row
    // of each letter.
    final List<String> sections = sectioned
        ? <String>[
            for (final VaultContact c in contacts)
              ContactSorting.sectionOf(
                  ContactSorting.sortName(c, byLastName: byLastName)),
          ]
        : const <String>[];
    final Map<String, int> firstRow = <String, int>{};
    for (int i = 0; i < sections.length; i += 1) {
      firstRow.putIfAbsent(sections[i], () => i);
    }
    final bool showIndex = sectioned &&
        _query.isEmpty &&
        firstRow.length > 1 &&
        contacts.length >= 15;

    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: _loadContacts,
          child: CustomScrollView(
            controller: _listScroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                // Room for the letter strip, so it doesn't sit on the
                // settings and sort buttons.
                child: Padding(
                  padding:
                      EdgeInsetsDirectional.only(end: showIndex ? 14 : 0),
                  child: Column(
                  key: _listHeaderKey,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSearchHeader(),
                    const LegacyImportBanner(),
                    if (_savedContacts.isEmpty) _buildGoogleImportBanner(),
                    if (_permissionDenied)
                      Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: Text(
                          context.l10n.contactsPermissionDeniedShowingVault,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Text(
                        context.l10n.contactsCount(contacts.length),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    if (contacts.isEmpty)
                      Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                            child:
                                Text(context.l10n.noContactsMatchTheCurrent)),
                      ),
                  ],
                ),
                ),
              ),
              SliverFixedExtentList(
                itemExtent: _rowExtent,
                delegate: SliverChildBuilderDelegate(
                  (BuildContext context, int i) {
                    if (!sectioned) {
                      return _buildContactTile(contacts[i]);
                    }
                    // The letter sits beside the first contact under it.
                    return Row(
                      children: [
                        SizedBox(
                          width: 40,
                          child: firstRow[sections[i]] == i
                              ? Center(
                                  child: Text(
                                    sections[i],
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                  ),
                                )
                              : null,
                        ),
                        Expanded(
                          child: _buildContactTile(
                            contacts[i],
                            contentPadding: EdgeInsetsDirectional.only(
                                start: 4, end: showIndex ? 32 : 16),
                          ),
                        ),
                      ],
                    );
                  },
                  childCount: contacts.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 96)),
            ],
          ),
        ),
        if (showIndex)
          PositionedDirectional(
            end: 2,
            top: 8,
            bottom: 104,
            child: AlphabetIndex(
              letters: firstRow.keys.toList(),
              onLetter: (String letter) => _jumpToRow(firstRow[letter]!),
            ),
          ),
      ],
    );
  }

  Widget _buildHighlightsSection(String title, List<VaultContact> contacts) {
    if (contacts.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ...contacts.take(10).map(_buildContactTile),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHighlightsTab() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final List<VaultContact> pinned = _highlightPinned;
    final List<VaultContact> favorites = _highlightFavorites;
    final List<VaultContact> frequent = _highlightFrequent;

    return RefreshIndicator(
      onRefresh: _loadContacts,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHighlightsSection(context.l10n.pinned, pinned),
          _buildHighlightsSection(context.l10n.favorites, favorites),
          _buildHighlightsSection(context.l10n.frequent, frequent),
          if (pinned.isEmpty && favorites.isEmpty && frequent.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.only(top: 40),
                child: Text(
                    context.l10n.noHighlightsYetStarPin),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSharedBooksTile() {
    final SharedBooksState shared = ref.watch(sharedBooksProvider);
    final int joins =
        (ref.watch(ztPendingJoinsProvider).value ?? const <PendingJoin>[])
            .length;
    return ListTile(
      key: const Key('organize_shared_books'),
      leading: Badge(
        isLabelVisible: joins > 0,
        label: Text('$joins'),
        child: const Icon(Icons.group_outlined),
      ),
      title: Text(context.l10n.sharedBooksTile(shared.books.length)),
      subtitle: Text(context.l10n.sharedBooksHint),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => SharedBooksPage(myContacts: _savedContacts),
      )),
    );
  }

  Widget _buildKeepInTouchTile() {
    final DateTime now = DateTime.now();
    final int due = touchStatuses(
      goals: ref.watch(keepInTouchGoalsProvider).value ??
          const <KeepInTouch>[],
      contacts: _savedContacts,
      phoneItems: linkedItems(ref, LinkedApp.phone),
      now: now,
    ).where((TouchStatus s) => s.isDue(now)).length;
    return ListTile(
      key: const Key('organize_keep_in_touch'),
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.favorite_border),
      title: Text(context.l10n.keepInTouchDue(due)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => KeepInTouchPage(contacts: _savedContacts),
      )),
    );
  }

  Widget _buildOrganizeTab() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: _loadContacts,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(context.l10n.trash),
              subtitle: Text(context.l10n.deletedContactsKeptFor30),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const TrashPage())),
            ),
          ),
          const SizedBox(height: 12),
          // Shared address books go through the account: not for
          // contacts kept on this device only.
          if (!ref.watch(ztLocalVaultOpenProvider))
            Card(child: _buildSharedBooksTile()),
          if (QrScanPage.isSupported) ...[
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.qr_code_scanner),
                title: Text(context.l10n.scanAContactQrCode),
                subtitle: Text(context.l10n.addAContactSomeoneShows),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  if (await QrScanPage.scanAndImport(context) && mounted) {
                    await _loadContacts(quiet: true);
                  }
                },
              ),
            ),
          ],
          if (ref.watch(cardScannerProvider).isSupported) ...[
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.document_scanner_outlined),
                title: Text(context.l10n.scanABusinessCard),
                subtitle: Text(
                    context.l10n.readOnThisPhoneThe),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final VaultContact? saved =
                      await scanBusinessCard(context, ref);
                  if (saved != null && mounted) {
                    await _loadContacts(quiet: true);
                  }
                },
              ),
            ),
          ],
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(context.l10n.labels,
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                      TextButton(
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const LabelsPage(),
                            ),
                          );
                          if (mounted) {
                            await _loadContacts(quiet: true);
                          }
                        },
                        child: Text(context.l10n.manageLabels),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_labelCounts.isEmpty)
                    Text(context.l10n.noLabelsYet)
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _labelCounts.entries
                          .map((MapEntry<String, int> entry) {
                        return ActionChip(
                          label: Text('${entry.key} (${entry.value})'),
                          onPressed: () {
                            setState(() {
                              _tabIndex = 0;
                              _activeLabelFilter = entry.key;
                            });
                          },
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.smartGroups,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ListTile(
                    key: const Key('organize_birthdays'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.cake_outlined),
                    title: Text(
                        context.l10n.birthdaysSoon(_healthSummary.upcomingBirthdays.length)),
                    subtitle: Text(context.l10n.birthdaysAndReminders),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _openBirthdays,
                  ),
                  _buildKeepInTouchTile(),
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.access_time_outlined),
                    title: Text(
                        context.l10n.staleContacts(_healthSummary.staleContacts.length)),
                  ),
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.phone_disabled_outlined),
                    title: Text(
                        context.l10n.missingPhone(_healthSummary.missingPhoneContacts.length)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.duplicateCleanup,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (_duplicateGroups.isEmpty)
                    Text(context.l10n.noDuplicatesDetected)
                  else
                    ..._duplicateGroups.map((ContactDuplicateGroup group) {
                      return ListTile(
                        key: ValueKey<String>(
                            'duplicate-${DuplicateDismissals.keyOf(group)}-${group.reason}'),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        onTap: () => _reviewDuplicateGroup(group),
                        leading: const Icon(Icons.merge_type_outlined),
                        title: Text(
                          '${duplicateReasonLabel(group.reason)} (${group.contacts.length})',
                        ),
                        subtitle: Text(
                          group.contacts
                              .map((VaultContact c) => c.displayName)
                              .join(', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            TextButton(
                              onPressed: () => _mergeDuplicateGroup(group),
                              child: Text(context.l10n.merge),
                            ),
                            IconButton(
                              tooltip: context.l10n.notADuplicate,
                              icon: const Icon(Icons.close),
                              onPressed: () => _dismissDuplicateGroup(group),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool selecting = _selected.isNotEmpty && _tabIndex == 0;
    return PopScope(
      // Back clears the ticks before it leaves the app.
      canPop: !selecting,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) setState(_selected.clear);
      },
      child: _buildScaffold(selecting),
    );
  }

  Future<void> _createContact() async {
    final VaultContact? created = await Navigator.of(context)
        .push<VaultContact>(MaterialPageRoute<VaultContact>(
            builder: (_) => CreateContactPage()));
    if (created != null && mounted) {
      await _loadContacts();
    }
  }

  void _selectTab(int value) {
    setState(() {
      _tabIndex = value;
      _selected.clear();
    });
  }

  /// The contacts list, and on wide screens the open contact beside it.
  Widget _buildContactsPane() {
    if (!_twoPane) return _buildContactsTab();
    return Row(
      children: <Widget>[
        SizedBox(width: 400, child: _buildContactsTab()),
        const VerticalDivider(width: 1),
        Expanded(
          child: Navigator(
            key: _paneNavigator,
            onGenerateRoute: (RouteSettings settings) =>
                MaterialPageRoute<void>(
              settings: settings,
              builder: (BuildContext context) => Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.person_outline,
                          size: 64,
                          color: Theme.of(context).colorScheme.outline),
                      const SizedBox(height: 12),
                      Text(context.l10n.pickAContactToSeeItHere),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScaffold(bool selecting) {
    final bool rail = MediaQuery.sizeOf(context).width >= railWidth;
    final List<({IconData icon, IconData selected, String label})> tabs =
        <({IconData icon, IconData selected, String label})>[
      (
        icon: Icons.people_alt_outlined,
        selected: Icons.people_alt,
        label: context.l10n.contacts,
      ),
      (
        icon: Icons.star_outline,
        selected: Icons.star,
        label: context.l10n.highlights,
      ),
      (
        icon: Icons.folder_open_outlined,
        selected: Icons.folder_open,
        label: context.l10n.organize,
      ),
    ];
    final Widget pages = IndexedStack(
      index: _tabIndex,
      children: [
        _buildContactsPane(),
        _buildHighlightsTab(),
        _buildOrganizeTab(),
      ],
    );
    return Scaffold(
      appBar: selecting ? _buildSelectionBar() : null,
      body: SafeArea(
        child: rail
            ? Row(
                children: <Widget>[
                  NavigationRail(
                    key: const Key('home_rail'),
                    selectedIndex: _tabIndex,
                    onDestinationSelected: _selectTab,
                    labelType: NavigationRailLabelType.all,
                    leading: selecting
                        ? null
                        : Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: FloatingActionButton(
                              heroTag: 'rail_new_contact',
                              tooltip: context.l10n.newContact,
                              onPressed: _createContact,
                              child: const Icon(Icons.add),
                            ),
                          ),
                    destinations: <NavigationRailDestination>[
                      for (final tab in tabs)
                        NavigationRailDestination(
                          icon: Icon(tab.icon),
                          selectedIcon: Icon(tab.selected),
                          label: Text(tab.label),
                        ),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: pages),
                ],
              )
            : pages,
      ),
      floatingActionButton: selecting || rail
          ? null
          : FloatingActionButton.large(
              tooltip: context.l10n.newContact,
              onPressed: _createContact,
              child: Icon(Icons.add),
            ),
      bottomNavigationBar: rail
          ? null
          : NavigationBar(
              selectedIndex: _tabIndex,
              onDestinationSelected: _selectTab,
              destinations: [
                for (final tab in tabs)
                  NavigationDestination(
                      icon: Icon(tab.icon),
                      selectedIcon: Icon(tab.selected),
                      label: tab.label),
              ],
            ),
    );
  }

  @override
  void dispose() {
    _openedContactSubscription?.cancel();
    _incomingSubscription?.cancel();
    _reminderTaps?.cancel();
    _phoneCalls?.close();
    _goals?.close();
    _storeChanges?.cancel();
    _reloadDebounce?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    _listScroll.dispose();
    super.dispose();
  }
}
