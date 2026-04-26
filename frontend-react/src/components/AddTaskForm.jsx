// src/components/AddTaskForm.jsx
import React, { useState } from 'react';

/**
 * Formulaire d'ajout d'une nouvelle tâche.
 * Props :
 *  - onAdd(title) : callback appelé avec le titre saisi
 *  - loading      : désactive le bouton pendant l'appel API
 */
export default function AddTaskForm({ onAdd, loading }) {
  const [title, setTitle] = useState('');
  const [error, setError] = useState('');

  const handleSubmit = (e) => {
    e.preventDefault();
    const trimmed = title.trim();

    if (!trimmed) {
      setError('Le titre ne peut pas être vide.');
      return;
    }

    setError('');
    onAdd(trimmed);
    setTitle('');
  };

  return (
    <form className="add-form" onSubmit={handleSubmit} noValidate>
      <div className="add-form-row">
        <input
          type="text"
          className={`add-input ${error ? 'input-error' : ''}`}
          value={title}
          onChange={(e) => { setTitle(e.target.value); setError(''); }}
          placeholder="Nouvelle tâche…"
          disabled={loading}
          maxLength={255}
          aria-label="Titre de la tâche"
        />
        <button
          type="submit"
          className="add-button"
          disabled={loading || !title.trim()}
        >
          {loading ? '…' : '+ Ajouter'}
        </button>
      </div>
      {error && <p className="form-error">{error}</p>}
    </form>
  );
}
