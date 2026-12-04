import { Handle, Position, type NodeProps } from '@xyflow/react'
import type { BoltNode as BoltNodeModel } from '../types'

export const BoltNode = ({ id, data, selected }: NodeProps<BoltNodeModel>) => {
  const issueText = data.issues?.join('\n')
  const selectedClass = selected ? ' selected' : ''
  const invalidClass = issueText ? ' invalid' : ''
  return (
    <article className={`graph-node bolt-node${selectedClass}${invalidClass}`}>
      <Handle type="target" position={Position.Left} aria-label="Bolt input" />
      <span className="node-kind">Bolt</span>
      <strong>{id}</strong>
      <span>{data.processingTimeMs} ms · {data.threads} threads</span>
      <span>queue {data.queueCapacity}</span>
      {issueText ? <span className="node-issue">{issueText}</span> : null}
      <Handle type="source" position={Position.Right} aria-label="Bolt output" />
    </article>
  )
}
