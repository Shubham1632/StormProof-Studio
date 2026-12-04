import { Handle, Position, type NodeProps } from '@xyflow/react'
import type { SpoutNode as SpoutNodeModel } from '../types'

export const SpoutNode = ({ id, data, selected }: NodeProps<SpoutNodeModel>) => {
  const issueText = data.issues?.join('\n')
  const selectedClass = selected ? ' selected' : ''
  const invalidClass = issueText ? ' invalid' : ''
  return (
    <article className={`graph-node spout-node${selectedClass}${invalidClass}`}>
      <span className="node-kind">Spout</span>
      <strong>{id}</strong>
      <span>every {data.intervalMs} ms</span>
      {issueText ? <span className="node-issue">{issueText}</span> : null}
      <Handle type="source" position={Position.Right} aria-label="Spout output" />
    </article>
  )
}
