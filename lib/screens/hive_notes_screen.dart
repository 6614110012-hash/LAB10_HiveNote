import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/hive_category.dart';
import '../models/hive_note.dart';
import '../providers/hive_notes_provider.dart';

class HiveNotesScreen extends StatefulWidget {
  const HiveNotesScreen({super.key});

  @override
  State<HiveNotesScreen> createState() => _HiveNotesScreenState();
}

class _HiveNotesScreenState extends State<HiveNotesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditor({HiveNote? existing}) async {
    final provider = context.read<HiveNotesProvider>();

    final result = await showModalBottomSheet<_NoteEditorResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) =>
          _NoteEditorSheet(categories: provider.categories, existing: existing),
    );

    if (!mounted || result == null) return;

    if (existing == null) {
      await provider.addNote(
        HiveNote(
          id: '',
          title: result.title,
          content: result.content,
          categoryId: result.categoryId,
          isPinned: result.isPinned,
          tags: result.tags,
        ),
      );
    } else {
      await provider.updateNote(
        existing.copyWith(
          title: result.title,
          content: result.content,
          categoryId: result.categoryId,
          isPinned: result.isPinned,
          tags: result.tags,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HiveNotesProvider>(
      builder: (context, provider, _) {
        final pinned = provider.pinnedNotes;
        final others = provider.unpinnedNotes;

        if (_searchController.text != provider.searchQuery) {
          _searchController.text = provider.searchQuery;
          _searchController.selection = TextSelection.collapsed(
            offset: _searchController.text.length,
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Hive Notes'),
            actions: [
              IconButton(
                tooltip: 'ล้างตัวกรอง',
                onPressed:
                    provider.searchQuery.isEmpty &&
                        provider.selectedCategoryId == null &&
                        provider.selectedTag == null
                    ? null
                    : provider.clearFilters,
                icon: const Icon(Icons.filter_alt_off),
              ),
              PopupMenuButton<_MoreAction>(
                tooltip: 'เมนู',
                onSelected: (value) async {
                  switch (value) {
                    case _MoreAction.showAll:
                      provider.clearFilters();
                      break;
                    case _MoreAction.showPinned:
                      // no separate filter in provider; keep as UI convenience: scroll to pinned.
                      if (pinned.isNotEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('โน้ตที่ปักหมุดอยู่ด้านบนสุดแล้ว'),
                          ),
                        );
                      }
                      break;
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: _MoreAction.showAll,
                    child: Text('แสดงทั้งหมด'),
                  ),
                  PopupMenuItem(
                    value: _MoreAction.showPinned,
                    child: Text('ไปที่โน้ตปักหมุด'),
                  ),
                ],
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: provider.isLoading ? null : () => _openEditor(),
            icon: const Icon(Icons.add),
            label: const Text('เพิ่มโน้ต'),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          hintText: 'ค้นหา (หัวข้อ/เนื้อหา/แท็ก)',
                          suffixIcon: provider.searchQuery.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'ล้างคำค้นหา',
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    provider.search('');
                                  },
                                ),
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: provider.search,
                      ),
                      const SizedBox(height: 10),
                      _FiltersRow(
                        categories: provider.categories,
                        allTags: provider.allTags,
                        selectedCategoryId: provider.selectedCategoryId,
                        selectedTag: provider.selectedTag,
                        onCategorySelected: provider.selectCategory,
                        onTagSelected: provider.selectTag,
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: provider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : (provider.notes.isEmpty
                            ? _EmptyState(onCreate: _openEditor)
                            : ListView(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  12,
                                  12,
                                  96,
                                ),
                                children: [
                                  if (pinned.isNotEmpty) ...[
                                    _SectionHeader(
                                      title: 'ปักหมุด',
                                      count: pinned.length,
                                    ),
                                    ...pinned.map(
                                      (n) => _NoteCard(
                                        note: n,
                                        category: provider.getCategoryById(
                                          n.categoryId,
                                        ),
                                        onTap: () => _openEditor(existing: n),
                                        onTogglePin: () =>
                                            provider.togglePin(n.id),
                                        onDelete: () =>
                                            provider.deleteNote(n.id),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  if (others.isNotEmpty) ...[
                                    _SectionHeader(
                                      title: 'โน้ต',
                                      count: others.length,
                                    ),
                                    ...others.map(
                                      (n) => _NoteCard(
                                        note: n,
                                        category: provider.getCategoryById(
                                          n.categoryId,
                                        ),
                                        onTap: () => _openEditor(existing: n),
                                        onTogglePin: () =>
                                            provider.togglePin(n.id),
                                        onDelete: () =>
                                            provider.deleteNote(n.id),
                                      ),
                                    ),
                                  ],
                                ],
                              )),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FiltersRow extends StatelessWidget {
  final List<HiveCategory> categories;
  final List<String> allTags;
  final String? selectedCategoryId;
  final String? selectedTag;
  final ValueChanged<String?> onCategorySelected;
  final ValueChanged<String?> onTagSelected;

  const _FiltersRow({
    required this.categories,
    required this.allTags,
    required this.selectedCategoryId,
    required this.selectedTag,
    required this.onCategorySelected,
    required this.onTagSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String?>(
            value: selectedCategoryId,
            decoration: const InputDecoration(
              labelText: 'หมวดหมู่',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('ทั้งหมด'),
              ),
              ...categories.map(
                (c) => DropdownMenuItem<String?>(
                  value: c.id,
                  child: Row(
                    children: [
                      Icon(c.iconData, size: 18, color: c.colorValue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(c.name, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            onChanged: (value) => onCategorySelected(value),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<String?>(
            value: selectedTag,
            decoration: const InputDecoration(
              labelText: 'แท็ก',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('ทั้งหมด'),
              ),
              ...allTags.map(
                (t) => DropdownMenuItem<String?>(
                  value: t,
                  child: Text(t, overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
            onChanged: (value) => onTagSelected(value),
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final Future<void> Function({HiveNote? existing}) onCreate;

  const _EmptyState({required this.onCreate});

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
              Icons.note_alt_outlined,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text('ยังไม่มีโน้ต', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'กด “เพิ่มโน้ต” เพื่อเริ่มจดบันทึก',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => onCreate(),
              icon: const Icon(Icons.add),
              label: const Text('สร้างโน้ตแรก'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;

  const _SectionHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
      child: Row(
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(width: 8),
          Text(
            '($count)',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final HiveNote note;
  final HiveCategory? category;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;

  const _NoteCard({
    required this.note,
    required this.category,
    required this.onTap,
    required this.onTogglePin,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoryColor = category?.colorValue ?? theme.colorScheme.secondary;

    final subtitle = note.content.trim().isEmpty ? '—' : note.content.trim();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 10,
                height: 44,
                decoration: BoxDecoration(
                  color: categoryColor.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            note.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        if (note.isPinned) ...[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.push_pin,
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: -8,
                      children: [
                        if (category != null)
                          _Pill(
                            label: category!.name,
                            icon: category!.iconData,
                            color: category!.colorValue,
                          ),
                        ...note.tags
                            .take(4)
                            .map(
                              (t) => _Pill(
                                label: t,
                                icon: Icons.tag,
                                color: theme.colorScheme.tertiary,
                              ),
                            ),
                        if (note.tags.length > 4)
                          _Pill(
                            label: '+${note.tags.length - 4}',
                            icon: Icons.more_horiz,
                            color: theme.colorScheme.outline,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Column(
                children: [
                  IconButton(
                    tooltip: note.isPinned ? 'เลิกปักหมุด' : 'ปักหมุด',
                    onPressed: onTogglePin,
                    icon: Icon(
                      note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                    ),
                  ),
                  IconButton(
                    tooltip: 'ลบ',
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('ลบโน้ต?'),
                          content: Text('ต้องการลบ “${note.title}” ใช่ไหม'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('ยกเลิก'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('ลบ'),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        onDelete();
                      }
                    },
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _Pill({required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Chip(
      visualDensity: const VisualDensity(horizontal: -2, vertical: -2),
      labelPadding: const EdgeInsets.only(right: 6),
      avatar: Icon(icon, size: 16, color: color),
      label: Text(
        label,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelMedium,
      ),
    );
  }
}

enum _MoreAction { showAll, showPinned }

class _NoteEditorResult {
  final String title;
  final String content;
  final String categoryId;
  final bool isPinned;
  final List<String> tags;

  const _NoteEditorResult({
    required this.title,
    required this.content,
    required this.categoryId,
    required this.isPinned,
    required this.tags,
  });
}

class _NoteEditorSheet extends StatefulWidget {
  final List<HiveCategory> categories;
  final HiveNote? existing;

  const _NoteEditorSheet({required this.categories, this.existing});

  @override
  State<_NoteEditorSheet> createState() => _NoteEditorSheetState();
}

class _NoteEditorSheetState extends State<_NoteEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final TextEditingController _tagsController;

  late String _categoryId;
  late bool _isPinned;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existing?.title ?? '',
    );
    _contentController = TextEditingController(
      text: widget.existing?.content ?? '',
    );
    _tagsController = TextEditingController(
      text: (widget.existing?.tags ?? []).join(', '),
    );

    _categoryId =
        widget.existing?.categoryId ??
        (widget.categories.isNotEmpty ? widget.categories.first.id : 'cat_1');
    _isPinned = widget.existing?.isPinned ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  List<String> _parseTags(String raw) {
    return raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    final titleText = widget.existing == null ? 'เพิ่มโน้ต' : 'แก้ไขโน้ต';

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    titleText,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'ปิด',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'หัวข้อ',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'กรุณาใส่หัวข้อ';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _contentController,
              decoration: const InputDecoration(
                labelText: 'เนื้อหา',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              minLines: 3,
              maxLines: 10,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _categoryId,
              decoration: const InputDecoration(
                labelText: 'หมวดหมู่',
                border: OutlineInputBorder(),
              ),
              items: widget.categories.isNotEmpty
                  ? widget.categories
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: c.id,
                            child: Row(
                              children: [
                                Icon(c.iconData, size: 18, color: c.colorValue),
                                const SizedBox(width: 8),
                                Text(c.name),
                              ],
                            ),
                          ),
                        )
                        .toList()
                  : const [
                      DropdownMenuItem(value: 'cat_1', child: Text('ทั่วไป')),
                    ],
              onChanged: (value) {
                if (value == null) return;
                setState(() => _categoryId = value);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tagsController,
              decoration: const InputDecoration(
                labelText: 'แท็ก (คั่นด้วย , )',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.tag),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              value: _isPinned,
              onChanged: (v) => setState(() => _isPinned = v),
              title: const Text('ปักหมุด'),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) return;

                  Navigator.pop(
                    context,
                    _NoteEditorResult(
                      title: _titleController.text.trim(),
                      content: _contentController.text.trim(),
                      categoryId: _categoryId,
                      isPinned: _isPinned,
                      tags: _parseTags(_tagsController.text),
                    ),
                  );
                },
                child: Text(widget.existing == null ? 'บันทึก' : 'อัปเดต'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
