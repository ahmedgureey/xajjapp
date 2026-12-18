import 'package:flutter/material.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/state/checklist_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';

/// S21 Travel checklist, "Liiska Diyaargarowga Safarka" (Phase 14).
///
/// Practical recommendations only, kept apart from religious obligations
/// (those are in the guides). Items that depend on changing official
/// rules say so.
class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  Future<ChecklistCatalog>? _catalog;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _catalog ??= ChecklistCatalog.load(AppScope.of(context).jsonLoader);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return FutureBuilder<ChecklistCatalog>(
      future: _catalog,
      builder: (context, snap) {
        final ChecklistCatalog? catalog = snap.data;
        if (catalog == null) {
          return AppScrollPage(
            screenId: 'S21',
            title: l10n.screenChecklist,
            children: [
              if (snap.hasError)
                InfoNote(text: l10n.checklistLoadError)
              else
                const SizedBox(height: AppSpacing.xxl),
            ],
          );
        }
        final ChecklistController c = AppScope.of(context).checklist;
        return ListenableBuilder(
          listenable: c,
          builder: (context, _) => _page(context, catalog, c),
        );
      },
    );
  }

  Widget _page(
    BuildContext context,
    ChecklistCatalog catalog,
    ChecklistController c,
  ) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final List<Widget> sections = [];
    // A custom item whose category is no longer in the catalog (content
    // update or damaged data) is shown in the first category, so it can
    // still be seen, edited and deleted (Phase 19, BUG-005). It used to be
    // hidden while still counted in the total.
    final Set<String> known = {for (final c in catalog.categories) c.id};
    final String? firstCategory = catalog.categories.firstOrNull?.id;
    String categoryOf(CustomChecklistItem i) =>
        known.contains(i.category) ? i.category : (firstCategory ?? i.category);
    for (final ChecklistCategory cat in catalog.categories) {
      final List<Widget> rows = [
        for (final ChecklistItem i in catalog.items)
          if (i.category == cat.id)
            _ItemRow(
              id: i.id,
              title: i.title.pick(locale) ?? i.id,
              note: i.note.pick(locale),
              kind: i.kind,
              checked: c.isChecked(i.id),
              onToggle: () => c.toggle(i.id),
            ),
        for (final CustomChecklistItem i in c.custom)
          if (categoryOf(i) == cat.id)
            _ItemRow(
              id: i.id,
              title: i.text,
              checked: i.checked,
              custom: true,
              onToggle: () => c.toggle(i.id),
              onEdit: () => _editCustom(context, catalog, c, i),
              onDelete: () => _deleteCustom(context, c, i),
            ),
      ];
      sections
        ..add(SectionHeader(title: cat.title.pick(locale) ?? cat.id))
        ..addAll(rows);
      if (rows.isEmpty) {
        sections.add(
          Text(
            l10n.checklistCategoryDone,
            key: ValueKey('checklist-empty-${cat.id}'),
            style: t.bodyMedium,
          ),
        );
      }
    }

    return AppScrollPage(
      screenId: 'S21',
      title: l10n.screenChecklist,
      children: [
        PageHero(
          icon: AppIcons.checklist,
          text: l10n.pageHeroBody('checklist'),
        ),
        ...sections,
      ],
    );
  }

  Future<void> _deleteCustom(
    BuildContext context,
    ChecklistController c,
    CustomChecklistItem i,
  ) async {
    final AppLocalizations l10n = context.l10n;
    final bool ok = await showAppConfirmDialog(
      context,
      title: l10n.checklistDeleteTitle,
      message: l10n.checklistDeleteBody(i.text),
      confirmLabel: l10n.checklistDelete,
    );
    if (ok) await c.delete(i.id);
  }

  /// Adds (when [item] is null) or edits a custom item.
  Future<void> _editCustom(
    BuildContext context,
    ChecklistCatalog catalog,
    ChecklistController c,
    CustomChecklistItem? item,
  ) async {
    final ({String text, String category})? r =
        await showDialog<({String text, String category})>(
          context: context,
          builder: (_) => _CustomItemDialog(
            catalog: catalog,
            initialText: item?.text ?? '',
            initialCategory: item?.category ?? catalog.categories.first.id,
            editing: item != null,
          ),
        );
    if (r == null) return;
    if (item == null) {
      await c.add(r.category, r.text);
    } else {
      await c.edit(item.id, r.text, category: r.category);
    }
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.id,
    required this.title,
    required this.checked,
    required this.onToggle,
    this.note,
    this.kind = ChecklistKind.practical,
    this.custom = false,
    this.onEdit,
    this.onDelete,
  });

  final String id;
  final String title;
  final String? note;
  final ChecklistKind kind;
  final bool checked;
  final bool custom;
  final VoidCallback onToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final String? tag = switch (kind) {
      ChecklistKind.official => l10n.checklistKindOfficial,
      ChecklistKind.ihram => l10n.checklistKindIhram,
      ChecklistKind.practical => custom ? l10n.checklistKindCustom : null,
    };
    final String subtitle = [
      if (checked) l10n.checklistItemDone,
      ?tag,
      ?note,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Material(
        color: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(color: p.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: CheckboxListTile(
          key: ValueKey('checklist-item-$id'),
          controlAffinity: ListTileControlAffinity.leading,
          value: checked,
          onChanged: (_) => onToggle(),
          title: Text(
            title,
            style: checked
                ? TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: p.textSecondary,
                  )
                : null,
          ),
          subtitle: subtitle.isEmpty ? null : Text(subtitle),
          secondary: custom
              ? PopupMenuButton<String>(
                  key: ValueKey('checklist-menu-$id'),
                  tooltip: l10n.checklistItemActions,
                  onSelected: (v) =>
                      v == 'edit' ? onEdit?.call() : onDelete?.call(),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      key: ValueKey('checklist-edit-$id'),
                      value: 'edit',
                      child: Text(l10n.checklistEdit),
                    ),
                    PopupMenuItem(
                      key: ValueKey('checklist-delete-$id'),
                      value: 'delete',
                      child: Text(l10n.checklistDelete),
                    ),
                  ],
                )
              : null,
        ),
      ),
    );
  }
}

class _CustomItemDialog extends StatefulWidget {
  const _CustomItemDialog({
    required this.catalog,
    required this.initialText,
    required this.initialCategory,
    required this.editing,
  });

  final ChecklistCatalog catalog;
  final String initialText;
  final String initialCategory;
  final bool editing;

  @override
  State<_CustomItemDialog> createState() => _CustomItemDialogState();
}

class _CustomItemDialogState extends State<_CustomItemDialog> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initialText,
  );
  late String _category = widget.initialCategory;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final String v = _text.text.trim();
    if (v.isEmpty) return;
    Navigator.of(context).pop((text: v, category: _category));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    return AlertDialog(
      title: Text(widget.editing ? l10n.checklistEditTitle : l10n.checklistAdd),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const ValueKey('checklist-text-field'),
              controller: _text,
              autofocus: true,
              maxLength: ChecklistController.maxTextLength,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(labelText: l10n.checklistItemLabel),
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              key: const ValueKey('checklist-category-field'),
              initialValue: _category,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.checklistCategoryLabel,
              ),
              items: [
                for (final ChecklistCategory c in widget.catalog.categories)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text(c.title.pick(locale) ?? c.id),
                  ),
              ],
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.dialogCancel),
        ),
        ListenableBuilder(
          listenable: _text,
          builder: (context, _) => FilledButton(
            key: const ValueKey('checklist-save'),
            onPressed: _text.text.trim().isEmpty ? null : _submit,
            child: Text(l10n.checklistSave),
          ),
        ),
      ],
    );
  }
}
