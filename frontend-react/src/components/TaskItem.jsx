// src/components/TaskItem.jsx
import React, { useState } from 'react';

export default function TaskItem({ task, onToggle, onDelete }) {
  const isDone = task.statut === 'Fait';
  const [showConfirm, setShowConfirm] = useState(false);

  const handleDeleteClick = () => setShowConfirm(true);
  const handleCancel = () => setShowConfirm(false);
  const handleConfirm = () => {
    setShowConfirm(false);
    onDelete(task.id);
  };

  return (
    <>
      <li className={`task-item ${isDone ? 'task-done' : ''}`}>
        <button
          className="task-check"
          onClick={() => onToggle(task.id)}
          title={isDone ? 'Marquer comme non fait' : 'Marquer comme fait'}
        >
          {isDone ? '✓' : ''}
        </button>

        <span className="task-title">{task.title}</span>

        <span className={`task-badge ${isDone ? 'badge-done' : 'badge-pending'}`}>
          {task.statut}
        </span>

        <button
          className="task-delete"
          onClick={handleDeleteClick}
          title="Supprimer"
        >
          ✕
        </button>
      </li>

      {/* Modal de confirmation */}
      {showConfirm && (
        <div className="modal-overlay">
          <div className="modal">
            <p className="modal-text">Supprimer cette tâche ?</p>
            <p className="modal-task-title">« {task.title} »</p>
            <div className="modal-actions">
              <button className="modal-cancel" onClick={handleCancel}>Annuler</button>
              <button className="modal-confirm" onClick={handleConfirm}>Supprimer</button>
            </div>
          </div>
        </div>
      )}
    </>
  );
}
