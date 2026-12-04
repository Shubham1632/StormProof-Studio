import { Handle, Position, type NodeProps } from '@xyflow/react'
import type { BoltNode as BoltNodeModel } from '../types'
import { NodeIssue } from './node-issue'

export const BoltNode = ({ id, data, selected }: NodeProps<BoltNodeModel>) => {
  const invalid = Boolean(data.issues?.length)
  const selectedClass = selected ? ' selected' : ''
  const invalidClass = invalid ? ' invalid' : ''
  return (
    <article className={`graph-node bolt-node${selectedClass}${invalidClass}`} aria-invalid={invalid}>
      <NodeIssue messages={data.issues} />
      <Handle type="target" position={Position.Left} aria-label="Bolt input" />
      <span className="node-kind">Bolt</span>
      <strong>{id}</strong>
      <span>{data.processingTimeMs} ms · {data.threads} threads</span>
      <span>queue {data.queueCapacity}</span>
      <Handle type="source" position={Position.Right} aria-label="Bolt output" />
    </article>
  )
}
