import { Handle, Position, type NodeProps } from '@xyflow/react'
import type { SpoutNode as SpoutNodeModel } from '../types'
import { NodeIssue } from './node-issue'

export const SpoutNode = ({ id, data, selected }: NodeProps<SpoutNodeModel>) => {
  const invalid = Boolean(data.issues?.length)
  const selectedClass = selected ? ' selected' : ''
  const invalidClass = invalid ? ' invalid' : ''
  return (
    <article className={`graph-node spout-node${selectedClass}${invalidClass}`} aria-invalid={invalid}>
      <NodeIssue messages={data.issues} />
      <span className="node-kind">Spout</span>
      <strong>{id}</strong>
      <span>every {data.intervalMs} ms</span>
      <Handle type="source" position={Position.Right} aria-label="Spout output" />
    </article>
  )
}
