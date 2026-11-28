import { Handle, Position, type NodeProps } from '@xyflow/react'
import type { SpoutNode as SpoutNodeModel } from '../types'

export const SpoutNode = ({ id, data, selected }: NodeProps<SpoutNodeModel>) => (
  <article className={`graph-node spout-node${selected ? ' selected' : ''}`}>
    <span className="node-kind">Spout</span>
    <strong>{id}</strong>
    <span>every {data.intervalMs} ms</span>
    <Handle type="source" position={Position.Right} aria-label="Spout output" />
  </article>
)
