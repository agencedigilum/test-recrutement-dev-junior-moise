// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import '../widgets/task_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TaskService _service = TaskService();
  final TextEditingController _controller = TextEditingController();

  List<Task> _tasks = [];
  bool _loading = false;
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _fetchTasks();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ── Toast ─────────────────────────────────────────────────────────────
  void _showToast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message, style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
        backgroundColor: isError ? const Color(0xFFEF4444) : const Color(0xFF22C55E),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ── Confirmation de suppression ────────────────────────────────────────
  void _showDeleteConfirm(Task task) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1D27),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Supprimer la tâche ?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          textAlign: TextAlign.center,
        ),
        content: Text(
          '« ${task.title} »',
          style: const TextStyle(color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          // Annuler
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFF22263A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text('Annuler'),
          ),
          const SizedBox(width: 8),
          // Supprimer
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _deleteTask(task.id);
            },
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text('Supprimer', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  // ── Chargement ─────────────────────────────────────────────────────────
  Future<void> _fetchTasks() async {
    setState(() => _loading = true);
    try {
      final tasks = await _service.getAll();
      setState(() => _tasks = tasks);
    } catch (e) {
      _showToast('Impossible de charger les tâches.', isError: true);
    } finally {
      setState(() => _loading = false);
    }
  }

  // ── Ajout ──────────────────────────────────────────────────────────────
  Future<void> _addTask() async {
    final title = _controller.text.trim();
    if (title.isEmpty) return;
    _controller.clear();
    try {
      final task = await _service.create(title);
      setState(() => _tasks.insert(0, task));
      _showToast('✓ Tâche créée avec succès !');
    } catch (e) {
      _showToast('Erreur lors de la création.', isError: true);
    }
  }

  // ── Basculer statut ────────────────────────────────────────────────────
  Future<void> _toggleTask(int id) async {
    try {
      final updated = await _service.toggle(id);
      setState(() {
        _tasks = _tasks.map((t) => t.id == id ? updated : t).toList();
      });
      final label = updated.statut == 'Fait' ? 'marquée comme faite' : 'marquée comme non faite';
      _showToast('✓ Tâche $label !');
    } catch (e) {
      _showToast('Erreur lors de la mise à jour.', isError: true);
    }
  }

  // ── Suppression ────────────────────────────────────────────────────────
  Future<void> _deleteTask(int id) async {
    try {
      await _service.delete(id);
      setState(() => _tasks.removeWhere((t) => t.id == id));
      _showToast('✓ Tâche supprimée avec succès !');
    } catch (e) {
      _showToast('Erreur lors de la suppression.', isError: true);
    }
  }

  // ── Filtrage ───────────────────────────────────────────────────────────
  List<Task> get _filtered {
    if (_filter == 'done')    return _tasks.where((t) => t.isDone).toList();
    if (_filter == 'pending') return _tasks.where((t) => !t.isDone).toList();
    return _tasks;
  }

  @override
  Widget build(BuildContext context) {
    final doneCount    = _tasks.where((t) => t.isDone).length;
    final pendingCount = _tasks.where((t) => !t.isDone).length;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1D27),
        title: const Text(
          '✓ TaskFlow',
          style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF6C63FF)),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: _fetchTasks,
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Stats ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _StatCard(label: 'Total',     value: _tasks.length,  color: Colors.white),
                const SizedBox(width: 10),
                _StatCard(label: 'En cours',  value: pendingCount,   color: const Color(0xFFFACC15)),
                const SizedBox(width: 10),
                _StatCard(label: 'Terminées', value: doneCount,      color: const Color(0xFF22C55E)),
              ],
            ),
          ),

          // ── Champ d'ajout ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Nouvelle tâche…',
                      hintStyle: TextStyle(color: Colors.grey.shade600),
                      filled: true,
                      fillColor: const Color(0xFF1A1D27),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    ),
                    onSubmitted: (_) => _addTask(),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                  onPressed: _addTask,
                  child: const Text('Ajouter', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ── Filtres ───────────────────────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _FilterChip(label: 'Toutes',    value: 'all',     current: _filter, onTap: (v) => setState(() => _filter = v)),
                const SizedBox(width: 8),
                _FilterChip(label: 'En cours',  value: 'pending', current: _filter, onTap: (v) => setState(() => _filter = v)),
                const SizedBox(width: 8),
                _FilterChip(label: 'Terminées', value: 'done',    current: _filter, onTap: (v) => setState(() => _filter = v)),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // ── Liste ─────────────────────────────────────────────────
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)))
                : _filtered.isEmpty
                    ? Center(
                        child: Text(
                          _filter == 'all' ? 'Aucune tâche. Ajoutez-en une !' : 'Aucune tâche ici.',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _fetchTasks,
                        child: ListView.builder(
                          itemCount: _filtered.length,
                          itemBuilder: (_, i) => TaskTile(
                            task: _filtered[i],
                            onToggle: () => _toggleTask(_filtered[i].id),
                            onDelete: () => _showDeleteConfirm(_filtered[i]),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

// ── Composants internes ──────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1D27),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text('$value', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label, value, current;
  final void Function(String) onTap;

  const _FilterChip({required this.label, required this.value, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = value == current;
    return GestureDetector(
      onTap: () => onTap(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF6C63FF) : const Color(0xFF1A1D27),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : Colors.grey.shade500,
            fontWeight: active ? FontWeight.w700 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}