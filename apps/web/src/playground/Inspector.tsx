import type { ChangeEvent } from 'react'
import type { PlaygroundEdge, PlaygroundNode } from './types'

interface InspectorProps {
  node: PlaygroundNode | undefined
  edge: PlaygroundEdge | undefined
  onNodeChange: (id: string, patch: Record<string, string | number>) => void
  onDeleteNode: (id: string) => void
  onDeleteEdge: (id: string) => void
  nodeCount: number
  edgeCount: number
  outgoingEdgeCount: number
  identifierError?: string
}

const NumberField = ({ label, value, onChange }: { label: string; value: number; onChange: (value: number) => void }) => {
  const handleChange = (event: ChangeEvent<HTMLInputElement>) => {
    const parsed = Number(event.currentTarget.value)
    if (Number.isInteger(parsed) && parsed >= 1) onChange(parsed)
  }

  return <label className="field"><span>{label}</span><input type="number" min="1" step="1" value={value} onChange={handleChange} /></label>
}

export const Inspector = ({ node, edge, onNodeChange, onDeleteNode, onDeleteEdge, nodeCount, edgeCount, identifierError }: InspectorProps) => {
  if (node) {
    return (
      <section className="inspector">
        <h2>{node.type === 'spout' ? 'Spout settings' : 'Bolt settings'}</h2>
        <label className="field"><span>Identifier</span><input value={node.id} onChange={(event) => onNodeChange(node.id, { id: event.currentTarget.value })} /></label>
        {identifierError ? <p className="error field-error">{identifierError}</p> : null}
        {node.type === 'spout' ? <NumberField label="Emission interval (ms)" value={node.data.intervalMs} onChange={(intervalMs) => onNodeChange(node.id, { intervalMs })} /> : (
          <>
            <NumberField label="Processing time (ms)" value={node.data.processingTimeMs} onChange={(processingTimeMs) => onNodeChange(node.id, { processingTimeMs })} />
            <NumberField label="Threads" value={node.data.threads} onChange={(threads) => onNodeChange(node.id, { threads })} />
            <NumberField label="Queue capacity" value={node.data.queueCapacity} onChange={(queueCapacity) => onNodeChange(node.id, { queueCapacity })} />
          </>
        )}
        <button className="danger-button" type="button" onClick={() => onDeleteNode(node.id)}>Delete node</button>
      </section>
    )
  }
  if (edge) {
    return (
      <section className="inspector">
        <h2>Connection</h2>
        <p className="summary-line">{edge.source} <span aria-hidden="true">→</span> {edge.target}</p>
        <button className="danger-button" type="button" onClick={() => onDeleteEdge(edge.id)}>Delete connection</button>
      </section>
    )
  }
  return <section className="inspector"><h2>Graph summary</h2><p className="summary-line">{nodeCount} nodes · {edgeCount} connections</p><p className="hint">Select a node or connection to edit it.</p></section>
}
