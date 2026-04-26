// lib/widgets/task_tile.dart
import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = task.isDone;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        // ── Icône de complétion ──────────────────────────────────────────
        leading: GestureDetector(
          onTap: onToggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDone ? const Color(0xFF22C55E) : Colors.transparent,
              border: Border.all(
                color: isDone ? const Color(0xFF22C55E) : Colors.grey.shade400,
                width: 2,
              ),
            ),
            child: isDone
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : null,
          ),
        ),

        // ── Titre ────────────────────────────────────────────────────────
        title: Text(
          task.title,
          style: TextStyle(
            decoration: isDone ? TextDecoration.lineThrough : null,
            color: isDone ? Colors.grey.shade500 : null,
            fontWeight: FontWeight.w500,
          ),
        ),

        // ── Badge statut ─────────────────────────────────────────────────
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: isDone
                  ? const Color(0xFF22C55E).withOpacity(0.15)
                  : const Color(0xFFFACC15).withOpacity(0.15),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              task.statut,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDone
                    ? const Color(0xFF22C55E)
                    : const Color(0xFFFACC15),
              ),
            ),
          ),
        ),
        isThreeLine: false,

        // ── Suppression ───────────────────────────────────────────────────
        trailing: IconButton(
          icon: const Icon(Icons.close, size: 18),
          onPressed: onDelete,
          color: Colors.grey.shade500,
          tooltip: 'Supprimer',
        ),
      ),
    );
  }
}
