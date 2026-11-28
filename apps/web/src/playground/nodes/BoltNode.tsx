import { Handle, Position, type NodeProps } from '@xyflow/react'
import type { BoltNode as BoltNodeModel } from '../types'

export const BoltNode = ({ id, data, selected }: NodeProps<BoltNodeModel>) => (
  <article className={`graph-node bolt-node${selected ? ' selected' : ''}`}>
    <Handle type="target" position={Position.Left} aria-label="Bolt input" />
    <span className="node-kind">Bolt</span>
    <strong>{id}</strong>
    <span>{data.processingTimeMs} ms · {data.threads} threads</span>
    <span>queue {data.queueCapacity}</span>
    <Handle type="source" position={Position.Right} aria-label="Bolt output" />
  </article>
)
