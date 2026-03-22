// lib/providers/hive_notes_provider.dart
// Note: ใช้ in-memory storage แทน Hive เพื่อรองรับ Flutter Web / PWA

import 'package:flutter/material.dart';
import '../models/hive_note.dart';
import '../models/hive_category.dart';

class HiveNotesProvider extends ChangeNotifier {
  // ── State ──────────────────────────────────────────────────────────────────
  List<HiveNote> _allNotes = [];
  List<HiveCategory> _categories = List.from(defaultCategories);

  String _searchQuery = '';
  String? _selectedCategoryId;
  String? _selectedTag;
  bool _isLoading = false;

  // ── Getters ────────────────────────────────────────────────────────────────
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String? get selectedCategoryId => _selectedCategoryId;
  String? get selectedTag => _selectedTag;
  List<HiveCategory> get categories => List.unmodifiable(_categories);

  List<HiveNote> get notes {
    var result = _allNotes.toList();

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result.where((n) {
        return n.title.toLowerCase().contains(q) ||
            n.content.toLowerCase().contains(q) ||
            n.tags.any((t) => t.toLowerCase().contains(q));
      }).toList();
    }

    if (_selectedCategoryId != null) {
      result = result.where((n) => n.categoryId == _selectedCategoryId).toList();
    }

    if (_selectedTag != null) {
      result = result.where((n) => n.tags.contains(_selectedTag)).toList();
    }

    result.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });

    return result;
  }

  List<HiveNote> get pinnedNotes => notes.where((n) => n.isPinned).toList();
  List<HiveNote> get unpinnedNotes => notes.where((n) => !n.isPinned).toList();

  List<String> get allTags {
    final tags = <String>{};
    for (final note in _allNotes) {
      tags.addAll(note.tags);
    }
    return tags.toList()..sort();
  }

  HiveCategory? getCategoryById(String? id) {
    if (id == null) return null;
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── Seed Data ──────────────────────────────────────────────────────────────
  HiveNotesProvider() {
    _seedData();
  }

  void _seedData() {
    _allNotes = [
      HiveNote(
        id: 'n1',
        title: 'Flutter PWA คืออะไร?',
        content: 'Progressive Web App ที่สร้างด้วย Flutter สามารถติดตั้งบนมือถือและ Desktop ผ่าน Browser ได้',
        categoryId: 'cat_5',
        isPinned: true,
        tags: ['flutter', 'pwa', 'web'],
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      HiveNote(
        id: 'n2',
        title: 'คำสั่ง Build PWA',
        content: 'flutter build web --release --no-tree-shake-icons\nจากนั้นรัน: python -m http.server 8000',
        categoryId: 'cat_2',
        tags: ['flutter', 'command'],
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      HiveNote(
        id: 'n3',
        title: 'ไอเดียโปรเจกต์ใหม่',
        content: 'แอปจดโน้ตแบบ Offline-first ด้วย Flutter + Hive',
        categoryId: 'cat_4',
        isPinned: false,
        tags: ['ไอเดีย', 'project'],
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
    ];
  }

  // ── CRUD ───────────────────────────────────────────────────────────────────
  Future<void> addNote(HiveNote note) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 200));
    final newNote = note.copyWith(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
    );
    _allNotes.insert(0, newNote);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateNote(HiveNote note) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 200));
    final idx = _allNotes.indexWhere((n) => n.id == note.id);
    if (idx != -1) _allNotes[idx] = note;

    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    _allNotes.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  Future<void> togglePin(String id) async {
    final idx = _allNotes.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _allNotes[idx] = _allNotes[idx].copyWith(isPinned: !_allNotes[idx].isPinned);
      notifyListeners();
    }
  }

  // ── Filters ────────────────────────────────────────────────────────────────
  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectCategory(String? id) {
    _selectedCategoryId = id;
    notifyListeners();
  }

  void selectTag(String? tag) {
    _selectedTag = tag;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategoryId = null;
    _selectedTag = null;
    notifyListeners();
  }
}
