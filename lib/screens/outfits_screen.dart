import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/outfit_provider.dart';
import '../providers/wardrobe_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/outfit_card.dart';
import 'add_outfit_screen.dart';

class OutfitsScreen extends StatelessWidget {
  const OutfitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Mis Outfits'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Consumer<OutfitProvider>(
              builder: (context, provider, _) => Chip(
                label: Text(
                  '${provider.outfits.length} conjuntos',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor: AppTheme.secondary.withOpacity(0.15),
                labelStyle: const TextStyle(color: AppTheme.secondary),
                side: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final wardrobeProvider = context.read<WardrobeProvider>();
          if (wardrobeProvider.allItems.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Primero añade prendas a tu armario'),
                backgroundColor: AppTheme.primary,
              ),
            );
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddOutfitScreen()),
          );
        },
        backgroundColor: AppTheme.secondary,
        icon: const Icon(Icons.add),
        label: const Text('Crear outfit'),
      ),
      body: Consumer<OutfitProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.outfits.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('✨', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  const Text(
                    'Sin outfits todavía',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Combina tus prendas para crear\nconjuntos increíbles',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            itemCount: provider.outfits.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OutfitCard(outfit: provider.outfits[index]),
              );
            },
          );
        },
      ),
    );
  }
}
