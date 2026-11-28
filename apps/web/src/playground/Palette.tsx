import type { DragEvent } from 'react'

interface PaletteProps {
  onAdd: (kind: 'spout' | 'bolt') => void
  onDragStart: (event: DragEvent<HTMLButtonElement>, kind: 'spout' | 'bolt') => void
}

export const Palette = ({ onAdd, onDragStart }: PaletteProps) => (
  <aside className="palette" aria-label="Node palette">
    <h2>Build topology</h2>
    <p>Choose a node or drag it onto the canvas.</p>
    <button className="palette-card spout-card" type="button" draggable onClick={() => onAdd('spout')} onDragStart={(event) => onDragStart(event, 'spout')}>
      <strong>Spout</strong><span>Emits a stream</span>
    </button>
    <button className="palette-card bolt-card" type="button" draggable onClick={() => onAdd('bolt')} onDragStart={(event) => onDragStart(event, 'bolt')}>
      <strong>Bolt</strong><span>Processes a stream</span>
    </button>
  </aside>
)
