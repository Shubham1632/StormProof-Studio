interface NodeIssueProps {
  messages: string[] | undefined
}

export const NodeIssue = ({ messages }: NodeIssueProps) => {
  if (!messages || messages.length === 0) return null
  return <p className="node-issue" role="alert">{messages.join('\n')}</p>
}
