// src/App.jsx
import React, { useState, useEffect, useCallback } from 'react';
import AddTaskForm from './components/AddTaskForm';
import TaskItem from './components/TaskItem';
import taskService from './services/taskService';
import './App.css';

export default function App() {
  const [tasks, setTasks]       = useState([]);
  const [loading, setLoading]   = useState(false);
  const [error, setError]       = useState('');
  const [toast, setToast]       = useState(null); // { message, type: 'success'|'error' }
  const [filter, setFilter]     = useState('all');

  // ── Toast auto-dismiss ────────────────────────────────────────────────
  const showToast = (message, type = 'success') => {
    setToast({ message, type });
    setTimeout(() => setToast(null), 3000);
  };

  // ── Chargement initial ────────────────────────────────────────────────
  const fetchTasks = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const res = await taskService.getAll();
      setTasks(res.data);
    } catch {
      setError("Impossible de charger les tâches. Vérifiez que l'API est démarrée.");
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => { fetchTasks(); }, [fetchTasks]);

  // ── Ajout ─────────────────────────────────────────────────────────────
  const handleAdd = async (title) => {
    setLoading(true);
    try {
      const res = await taskService.create(title);
      setTasks(prev => [res.data, ...prev]);
      showToast('✓ Tâche créée avec succès !');
    } catch {
      setError('Erreur lors de la création de la tâche.');
    } finally {
      setLoading(false);
    }
  };

  // ── Basculer statut ───────────────────────────────────────────────────
  const handleToggle = async (id) => {
    try {
      const res = await taskService.toggle(id);
      setTasks(prev => prev.map(t => t.id === id ? res.data : t));
      const label = res.data.statut === 'Fait' ? 'marquée comme faite' : 'marquée comme non faite';
      showToast(`✓ Tâche ${label} !`);
    } catch {
      setError('Erreur lors de la mise à jour du statut.');
    }
  };

  // ── Suppression ───────────────────────────────────────────────────────
  const handleDelete = async (id) => {
    try {
      await taskService.remove(id);
      setTasks(prev => prev.filter(t => t.id !== id));
      showToast('✓ Tâche supprimée avec succès !');
    } catch {
      setError('Erreur lors de la suppression.');
    }
  };

  // ── Filtrage ──────────────────────────────────────────────────────────
  const filtered = tasks.filter(t => {
    if (filter === 'done')    return t.statut === 'Fait';
    if (filter === 'pending') return t.statut === 'Non fait';
    return true;
  });

  const doneCount    = tasks.filter(t => t.statut === 'Fait').length;
  const pendingCount = tasks.filter(t => t.statut === 'Non fait').length;

  return (
    <div className="app">
      {/* ── Toast notification ── */}
      {toast && (
        <div className={`toast toast-${toast.type}`}>
          {toast.message}
        </div>
      )}

      <header className="app-header">
        <h1 className="app-title">
          <span className="title-icon">✓</span> TaskFlow
        </h1>
        <p className="app-subtitle">Gestion de tâches simple & efficace</p>
      </header>

      <main className="app-main">
        {/* Statistiques */}
        <div className="stats-bar">
          <div className="stat">
            <span className="stat-number">{tasks.length}</span>
            <span className="stat-label">Total</span>
          </div>
          <div className="stat stat-pending">
            <span className="stat-number">{pendingCount}</span>
            <span className="stat-label">En cours</span>
          </div>
          <div className="stat stat-done">
            <span className="stat-number">{doneCount}</span>
            <span className="stat-label">Terminées</span>
          </div>
        </div>

        {/* Formulaire d'ajout */}
        <AddTaskForm onAdd={handleAdd} loading={loading} />

        {/* Filtres */}
        <div className="filters">
          {['all', 'pending', 'done'].map(f => (
            <button
              key={f}
              className={`filter-btn ${filter === f ? 'active' : ''}`}
              onClick={() => setFilter(f)}
            >
              {f === 'all' ? 'Toutes' : f === 'pending' ? 'En cours' : 'Terminées'}
            </button>
          ))}
        </div>

        {/* Message d'erreur */}
        {error && (
          <div className="error-banner">
            ⚠ {error}
            <button onClick={() => setError('')} className="error-close">✕</button>
          </div>
        )}

        {/* Liste */}
        {loading && tasks.length === 0 ? (
          <div className="loading-state">Chargement des tâches…</div>
        ) : filtered.length === 0 ? (
          <div className="empty-state">
            {filter === 'all' ? 'Aucune tâche. Ajoutez-en une !' : 'Aucune tâche dans cette catégorie.'}
          </div>
        ) : (
          <ul className="task-list">
            {filtered.map(task => (
              <TaskItem
                key={task.id}
                task={task}
                onToggle={handleToggle}
                onDelete={handleDelete}
              />
            ))}
          </ul>
        )}
      </main>
    </div>
  );
}
