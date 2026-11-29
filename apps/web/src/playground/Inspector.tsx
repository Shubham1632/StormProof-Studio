import type { ChangeEvent } from 'react'
import type { PlaygroundEdge, PlaygroundNode, RoutingMode } from './types'

interface InspectorProps {
  node: PlaygroundNode | undefined
  edge: PlaygroundEdge | undefined
  onNodeChange: (id: string, patch: Record<string, string | number>) => void
  onDeleteNode: (id: string) => void
  onDeleteEdge: (id: string) => void
  onRoutingChange: (id: string, mode: RoutingMode) => void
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

export const Inspector = ({ node, edge, onNodeChange, onDeleteNode, onDeleteEdge, onRoutingChange, nodeCount, edgeCount, outgoingEdgeCount, identifierError }: InspectorProps) => {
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
    const routing = edge.data?.routing === 'broadcast' ? 'broadcast' : 'choice'
    return (
      <section className="inspector">
        <h2>Connection</h2>
        <p className="summary-line">{edge.source} <span aria-hidden="true">→</span> {edge.target}</p>
        <label className="field">
          <span>Routing</span>
          <select aria-label="Routing mode" value={routing} onChange={(event) => onRoutingChange(edge.id, event.currentTarget.value as RoutingMode)}>
            <option value="choice">choice</option>
            <option value="broadcast">broadcast</option>
          </select>
        </label>
        <p className="hint">{outgoingEdgeCount === 1 ? 'This is the only target of this source; both modes deliver the emission here.' : 'This mode applies to every outgoing connection of this source. Changing it updates the others.'}</p>
        <p className="hint">{routing === 'choice' ? 'The emission enters exactly one outgoing connection; which one is nondeterministic, so a later proof must hold for every target.' : 'The emission is copied onto every outgoing connection, so each downstream queue receives one arrival.'}</p>
        <button className="danger-button" type="button" onClick={() => onDeleteEdge(edge.id)}>Delete connection</button>
      </section>
    )
  }
  return <section className="inspector"><h2>Graph summary</h2><p className="summary-line">{nodeCount} nodes · {edgeCount} connections</p><p className="hint">Select a node or connection to edit it.</p></section>
}
