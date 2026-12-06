import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resepku/models/recipe.dart';
import 'package:resepku/providers/favorite_provider.dart';
import 'package:resepku/services/recipe_service.dart';
import 'package:resepku/widgets/recipe_hero.dart';
import 'package:resepku/widgets/recipe_image.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.recipe});

  final Recipe recipe;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage>
    with SingleTickerProviderStateMixin {
  late int _servings; // state lokal: hanya halaman ini yang butuh

  // Latihan 2: animasi hati yang "meletup" saat foto diketuk dua kali
  late final AnimationController _heartController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final Animation<double> _heartScale = Tween<double>(begin: 0, end: 1.2)
      .animate(CurvedAnimation(parent: _heartController, curve: Curves.elasticOut));

  @override
  void initState() {
    super.initState();
    _servings = widget.recipe.servings; // nilai awal dari data resep
  }

  @override
  void dispose() {
    _heartController.dispose();
    super.dispose();
  }

  // Latihan 2: ketuk dua kali hanya menambah favorit, tidak menghapus
  Future<void> _onDoubleTap() async {
    final favorites = context.read<FavoriteProvider>();
    if (!favorites.isFavorite(widget.recipe)) {
      favorites.toggle(widget.recipe);
    }
    await _heartController.forward(from: 0);
    if (mounted) await _heartController.reverse();
  }

  void _addServing() {
    setState(() => _servings++);
  }

  void _removeServing() {
    if (_servings > 1) {
      setState(() => _servings--);
    }
  }

  // Latihan 2: ubah nama dengan PUT /recipes/{id}
  Future<void> _editName() async {
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _RenameDialog(initialName: widget.recipe.name),
    );
    if (newName == null || newName.isEmpty || !mounted) return;

    final service = context.read<RecipeService>();
    try {
      final updated = await service.updateRecipe(widget.recipe.id, name: newName);
      // Setelah await, halaman bisa saja sudah ditutup
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Server mengubah nama menjadi "${updated.name}". '
            'dummyjson hanya menyimulasikan perubahan.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah nama: $e')),
      );
    }
  }

  // Latihan 2: hapus dengan DELETE /recipes/{id}
  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus resep?'),
        content: Text('"${widget.recipe.name}" akan dihapus dari server.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final service = context.read<RecipeService>();
    try {
      final isDeleted = await service.deleteRecipe(widget.recipe.id);
      if (!mounted) return;
      if (isDeleted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '"${widget.recipe.name}" dihapus. '
              'dummyjson hanya menyimulasikan penghapusan.',
            ),
          ),
        );
        Navigator.pop(context); // tutup halaman detail
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server tidak menghapus resep.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final totalCalories = recipe.caloriesPerServing * _servings;
    final isFavorite = context.watch<FavoriteProvider>().isFavorite(recipe);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.name),
        actions: [
          IconButton(
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
            onPressed: () => context.read<FavoriteProvider>().toggle(recipe),
          ),
          // Latihan 2: menu ubah nama dan hapus
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') _editName();
              if (value == 'delete') _confirmDelete();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'edit',
                child: ListTile(
                  leading: Icon(Icons.edit_outlined),
                  title: Text('Ubah nama'),
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete_outline),
                  title: Text('Hapus'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Latihan 2: ketuk dua kali foto untuk menjadikannya favorit
          GestureDetector(
            onDoubleTap: _onDoubleTap,
            child: Stack(
              alignment: Alignment.center,
              children: [
                RecipeHero(
                  recipeId: recipe.id, // tag sama dengan di daftar dan grid
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: RecipeImage(url: recipe.image),
                    ),
                  ),
                ),
                ScaleTransition(
                  scale: _heartScale,
                  child: const Icon(Icons.favorite, size: 96, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${recipe.cuisine} • ${recipe.difficulty} • ${recipe.totalTimeMinutes} menit',
            style: textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Text('Porsi', style: textTheme.titleMedium),
                  const Spacer(),
                  IconButton.filledTonal(
                    onPressed: _servings > 1 ? _removeServing : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('$_servings', style: textTheme.titleLarge),
                  ),
                  IconButton.filledTonal(
                    onPressed: _addServing,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('Total kalori: $totalCalories kkal', style: textTheme.titleMedium),
          const SizedBox(height: 24),
          Text('Bahan', style: textTheme.titleLarge),
          for (final item in recipe.ingredients)
            ListTile(
              dense: true,
              leading: const Icon(Icons.check_circle_outline),
              title: Text(item),
            ),
          if (recipe.instructions.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Langkah', style: textTheme.titleLarge),
            for (final (index, step) in recipe.instructions.indexed)
              ListTile(
                dense: true,
                leading: CircleAvatar(radius: 12, child: Text('${index + 1}')),
                title: Text(step),
              ),
          ],
        ],
      ),
    );
  }
}

/// Latihan 2: dialog berisi TextField untuk nama baru.
/// Dibuat StatefulWidget agar TextEditingController di-dispose
/// setelah dialog benar-benar tertutup.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initialName});

  final String initialName;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah nama resep'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Nama baru'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
