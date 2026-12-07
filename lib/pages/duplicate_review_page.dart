import 'package:flutter/material.dart';
import 'package:zerotrust_contacts/l10n/l10n.dart';
import 'package:zerotrust_contacts/models/vault_contact.dart';
import 'package:zerotrust_contacts/pages/contact_detail_page.dart';
import 'package:zerotrust_contacts/widgets/contact_avatar.dart';

/// What the user chose on [DuplicateReviewPage].
enum DuplicateReviewResult { merge, notDuplicate }

/// Shows the contacts of one duplicate suggestion side by side, as cards,
/// so the user can tell whether they are the same person before merging.
///
/// Pops with the choice; the caller does the merge or the dismissal. Pops
/// with null when the user only looked, or when opening a card left fewer
/// than two contacts to compare.
class DuplicateReviewPage extends StatefulWidget {
  const DuplicateReviewPage({super.key, required this.group, this.loadCurrent});

  final ContactDuplicateGroup group;

  /// Reads the contacts with the given ids as they are now (deleted ones
  /// left out). Called after a card was opened, where the contact may have
  /// been edited or deleted.
  final Future<List<VaultContact>> Function(List<String> ids)? loadCurrent;

  @override
  State<DuplicateReviewPage> createState() => _DuplicateReviewPageState();
}

class _DuplicateReviewPageState extends State<DuplicateReviewPage> {
  late List<VaultContact> _contacts = widget.group.contacts;

  Future<void> _openContact(VaultContact contact) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ContactDetailPage(contact: contact),
      ),
    );
    final Future<List<VaultContact>> Function(List<String>)? load =
        widget.loadCurrent;
    if (load == null || !mounted) return;
    final List<VaultContact> now = await load(
        _contacts.map((VaultContact c) => c.id).toList());
    if (!mounted) return;
    if (now.length < 2) {
      // Nothing left to compare.
      Navigator.of(context).pop();
      return;
    }
    setState(() => _contacts = now);
  }

  @override
  Widget build(BuildContext context) {
    final ContactDuplicateGroup group = widget.group;
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.compareContacts)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            '${duplicateReasonLabel(group.reason)} (${_contacts.length})',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.tapACardToOpen,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          for (final VaultContact contact in _contacts) ...<Widget>[
            _ContactCard(
              contact: contact,
              onTap: () => _openContact(contact),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: <Widget>[
              // ZtTheme buttons are as wide as they can be: in a Row each
              // one needs its own share of the width.
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey<String>('review-not-duplicate'),
                  onPressed: () => Navigator.of(context)
                      .pop(DuplicateReviewResult.notDuplicate),
                  child: Text(
                    context.l10n.notADuplicate,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const ValueKey<String>('review-merge'),
                  onPressed: () =>
                      Navigator.of(context).pop(DuplicateReviewResult.merge),
                  child: Text(
                    context.l10n.merge,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.contact, required this.onTap});

  final VaultContact contact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<Widget> rows = <Widget>[
      for (final String phone in contact.phones)
        _DetailRow(
          icon: Icons.phone_outlined,
          value: phone,
          label: contact.typeLabel('phone', phone,
              fallback: context.l10n.phoneLabel),
          leftToRight: true,
        ),
      for (final String email in contact.emails)
        _DetailRow(
          icon: Icons.email_outlined,
          value: email,
          label:
              contact.typeLabel('email', email, fallback: context.l10n.email),
          leftToRight: true,
        ),
      for (final String address in contact.addresses)
        _DetailRow(
          icon: Icons.place_outlined,
          value: address,
          label: contact.typeLabel('address', address,
              fallback: context.l10n.address),
        ),
      if (contact.company.isNotEmpty)
        _DetailRow(
          icon: Icons.apartment_outlined,
          value: contact.company,
          label: context.l10n.company,
        ),
      for (final String birthday in contact.birthdays)
        _DetailRow(
          icon: Icons.cake_outlined,
          value: birthday,
          label: context.l10n.birthday,
        ),
      if (contact.labels.isNotEmpty)
        _DetailRow(
          icon: Icons.label_outline,
          value: contact.labels.join(', '),
        ),
      if (contact.notes.isNotEmpty)
        _DetailRow(
          icon: Icons.notes_outlined,
          value: contact.notes,
          label: context.l10n.notes,
          maxLines: 3,
        ),
    ];
    return Card(
      key: ValueKey<String>('review-card-${contact.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  ContactAvatar(contact: contact, radius: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      contact.displayName,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              if (rows.isNotEmpty) const SizedBox(height: 8),
              ...rows,
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.value,
    this.label,
    this.leftToRight = false,
    this.maxLines = 2,
  });

  final IconData icon;
  final String value;
  final String? label;

  /// Phone numbers and emails read left-to-right on any screen.
  final bool leftToRight;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  heightFactor: 1,
                  child: Text(
                    value,
                    textDirection: leftToRight ? TextDirection.ltr : null,
                    maxLines: maxLines,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (label != null && label!.isNotEmpty)
                  Text(
                    label!,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
