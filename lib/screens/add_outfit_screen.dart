import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/clothing_item.dart';
import '../models/outfit.dart';
import '../providers/wardrobe_provider.dart';
import '../providers/outfit_provider.dart';
import '../theme/app_theme.dart';

class AddOutfitScreen extends StatefulWidget {
  final Outfit? outfit;

  const AddOutfitScreen({super.key, this.outfit});

  @override
  State<AddOutfitScreen> createState() => _AddOutfitScreenState();
}

class _AddOutfitScreenState extends State<AddOutfitScreen> {
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  final _occasionController = TextEditingController();

  final Set<String> _selectedItemIds = {};
  bool _isSaving = false;

  bool get _isEditing => widget.outfit != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _nameController.text = widget.outfit!.name;
      _notesController.text = widget.outfit!.notes ?? '';
      _occasionController.text = widget.outfit!.occasion ?? '';
      _selectedItemIds.addAll(widget.outfit!.clothingItemIds);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    _occasionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, añade un nombre al outfit')),
      );
      return;
    }
    if (_selectedItemIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Selecciona al menos una prenda para el outfit')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final outfit = Outfit(
      id: _isEditing ? widget.outfit!.id : const Uuid().v4(),
      name: _nameController.text.trim(),
      clothingItemIds: _selectedItemIds.toList(),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      occasion: _occasionController.text.trim().isEmpty
          ? null
          : _occasionController.text.trim(),
      createdAt: _isEditing ? widget.outfit!.createdAt : DateTime.now(),
    );

    final provider = context.read<OutfitProvider>();
    if (_isEditing) {
      await provider.updateOutfit(outfit);
    } else {
      await provider.addOutfit(outfit);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final wardrobeProvider = context.watch<WardrobeProvider>();
    final allItems = wardrobeProvider.allItems;

    // Group by category
    final grouped = <ClothingCategory, List<ClothingItem>>{};
    for (final item in allItems) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar outfit' : 'Nuevo outfit'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    'Guardar',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.secondary,
                    ),
                  ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Name
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Nombre del outfit *',
              hintText: 'Ej: Look casual verano',
              prefixIcon: Icon(Icons.style_rounded),
            ),
          ),
          const SizedBox(height: 12),

          // Occasion
          TextFormField(
            controller: _occasionController,
            decoration: const InputDecoration(
              labelText: 'Ocasión',
              hintText: 'Ej: Trabajo, Fiesta, Sport...',
              prefixIcon: Icon(Icons.event_rounded),
            ),
          ),
          const SizedBox(height: 20),

          // Selected items preview
          if (_selectedItemIds.isNotEmpty) ...[
            _SelectedItemsPreview(
              selectedIds: _selectedItemIds,
              allItems: allItems,
              onRemove: (id) => setState(() => _selectedItemIds.remove(id)),
            ),
            const SizedBox(height: 20),
          ],

          // Item selector by category
          Text(
            'Selecciona las prendas (${_selectedItemIds.length})',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),

          ...grouped.entries.map((entry) {
            return _CategorySection(
              category: entry.key,
              items: entry.value,
              selectedIds: _selectedItemIds,
              onToggle: (id) {
                setState(() {
                  if (_selectedItemIds.contains(id)) {
                    _selectedItemIds.remove(id);
                  } else {
                    _selectedItemIds.add(id);
                  }
                });
              },
            );
          }),

          // Notes
          const SizedBox(height: 12),
          TextFormField(
            controller: _notesController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notas',
              hintText: 'Cuándo llevar este outfit...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _SelectedItemsPreview extends StatelessWidget {
  final Set<String> selectedIds;
  final List<ClothingItem> allItems;
  final ValueChanged<String> onRemove;

  const _SelectedItemsPreview({
    required this.selectedIds,
    required this.allItems,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final selected =
        allItems.where((i) => selectedIds.contains(i.id)).toList();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.secondary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.secondary.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tu outfit',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppTheme.secondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: selected.map((item) {
              return Chip(
                label: Text(
                  '${item.category.emoji} ${item.name}',
                  style: const TextStyle(fontSize: 12),
                ),
                deleteIcon: const Icon(Icons.close, size: 14),
                onDeleted: () => onRemove(item.id),
                backgroundColor: item.category.color.withOpacity(0.15),
                side: BorderSide.none,
                visualDensity: VisualDensity.compact,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final ClothingCategory category;
  final List<ClothingItem> items;
  final Set<String> selectedIds;
  final ValueChanged<String> onToggle;

  const _CategorySection({
    required this.category,
    required this.items,
    required this.selectedIds,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Text(category.emoji),
              const SizedBox(width: 6),
              Text(
                category.displayName,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: category.color,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final isSelected = selectedIds.contains(item.id);

              return GestureDetector(
                onTap: () => onToggle(item.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 90,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? category.color.withOpacity(0.2)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? category.color : Colors.grey.shade200,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (item.imagePath != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(item.imagePath!),
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                        )
                      else
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: category.color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              category.emoji,
                              style: const TextStyle(fontSize: 28),
                            ),
                          ),
                        ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          item.name,
                          style: const TextStyle(fontSize: 10),
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          Icons.check_circle,
                          color: category.color,
                          size: 16,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
