import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/wardrobe_provider.dart';
import '../models/clothing_item.dart';
import '../theme/app_theme.dart';
import '../widgets/clothing_card.dart';
import '../widgets/category_filter.dart';
import 'add_item_screen.dart';

class WardrobeScreen extends StatelessWidget {
  const WardrobeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Mi Armario'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Consumer<WardrobeProvider>(
              builder: (context, provider, _) => Chip(
                label: Text(
                  '${provider.allItems.length} prendas',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor: AppTheme.primary.withOpacity(0.15),
                labelStyle: const TextStyle(color: AppTheme.primary),
                side: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddItemScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Añadir prenda'),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Consumer<WardrobeProvider>(
              builder: (context, provider, _) => TextField(
                onChanged: provider.setSearchQuery,
                decoration: const InputDecoration(
                  hintText: 'Buscar por nombre, marca o color...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
          ),

          // Category filters
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: CategoryFilter(),
          ),

          // Grid of items
          Expanded(
            child: Consumer<WardrobeProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.items.isEmpty) {
                  return _EmptyState(
                    hasFilter: provider.selectedCategory != null ||
                        provider.searchQuery.isNotEmpty,
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: provider.items.length,
                  itemBuilder: (context, index) {
                    return ClothingCard(item: provider.items[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasFilter;

  const _EmptyState({required this.hasFilter});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            hasFilter ? '🔍' : '👚',
            style: const TextStyle(fontSize: 64),
          ),
          const SizedBox(height: 16),
          Text(
            hasFilter
                ? 'No hay prendas que coincidan'
                : 'Tu armario está vacío',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasFilter
                ? 'Prueba con otro filtro o búsqueda'
                : 'Pulsa + para añadir tu primera prenda',
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
