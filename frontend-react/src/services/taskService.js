// src/services/taskService.js
// Couche d'abstraction pour tous les appels à l'API Laravel

const API_BASE = import.meta.env.VITE_API_URL || 'http://localhost:8000/api';

/**
 * Gestion centralisée des erreurs HTTP
 */
async function handleResponse(res) {
  const data = await res.json();
  if (!res.ok) {
    const message = data?.message || `Erreur HTTP ${res.status}`;
    throw new Error(message);
  }
  return data;
}

const taskService = {
  /** Récupère toutes les tâches */
  getAll: () =>
    fetch(`${API_BASE}/tasks`).then(handleResponse),

  /** Crée une nouvelle tâche */
  create: (title) =>
    fetch(`${API_BASE}/tasks`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ title }),
    }).then(handleResponse),

  /** Bascule le statut d'une tâche */
  toggle: (id) =>
    fetch(`${API_BASE}/tasks/${id}`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
    }).then(handleResponse),

  /** Supprime une tâche */
  remove: (id) =>
    fetch(`${API_BASE}/tasks/${id}`, {
      method: 'DELETE',
    }).then(handleResponse),
};

export default taskService;
