import { useCallback, useMemo, useRef, useState } from 'react'
import type { components } from './api/schema'
import { toTopologyDocument } from './playground/document'
import { Playground } from './playground/Playground'
import { CompileDialog } from './playground/compile-dialog'
import type { PlaygroundGraph } from './playground/types'

const apiBase = import.meta.env.VITE_API_URL ?? 'http://localhost:8000'
type CompileResponse = components['schemas']['CompileResponse']
type ValidateResponse = components['schemas']['ValidateResponse']
type ValidationIssue = components['schemas']['ValidationIssue']

interface ValidationResult {
  key: string
  ok: boolean
  issues: ValidationIssue[]
}

const rejectionMessage = (body: unknown): string => {
  if (typeof body !== 'object' || body === null || !('detail' in body)) return 'The topology was rejected.'
  const detail = (body as { detail: unknown }).detail
  if (typeof detail === 'string' && detail) return detail
  if (Array.isArray(detail)) {
    const messages = detail.flatMap((item) => {
      if (typeof item !== 'object' || item === null || !('msg' in item)) return []
      const record = item as { msg: unknown, loc?: unknown }
      const loc = Array.isArray(record.loc) ? record.loc.filter((part) => part !== 'body').map(String).join('.') : ''
      const msg = String(record.msg)
      return [loc ? `${loc}: ${msg}` : msg]
    })
    if (messages.length > 0) return messages.join('\n')
  }
  return 'The topology was rejected.'
}

const rejectedIssue = (message: string): ValidationIssue => ({
  kind: 'structural',
  code: 'rejected',
  message,
  node_ids: [],
})

export default function App() {
  const [graph, setGraph] = useState<PlaygroundGraph>()
  const [leanSource, setLeanSource] = useState<string | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [running, setRunning] = useState(false)
  const [dialogOpen, setDialogOpen] = useState(false)
  const [result, setResult] = useState<ValidationResult | null>(null)
  const compileButtonRef = useRef<HTMLButtonElement>(null)
  const handleGraphChange = useCallback((nextGraph: PlaygroundGraph) => setGraph(nextGraph), [])
  const documentKey = useMemo(() => graph ? JSON.stringify(toTopologyDocument(graph)) : '', [graph])
  const activeResult = result?.key === documentKey ? result : null
  const validated = activeResult?.ok === true
  const issues = activeResult?.issues ?? []
  const bannerIssues = issues.filter((issue) => issue.node_ids.length === 0)
  const idle = !graph || graph.nodes.length === 0

  const readBody = async (response: Response) => {
    const rawBody = await response.text()
    let parsed: unknown = null
    try {
      parsed = rawBody ? JSON.parse(rawBody) : null
    } catch {
      parsed = null
    }
    return { rawBody, parsed }
  }

  const handleValidate = async () => {
    if (!graph) return
    const key = JSON.stringify(toTopologyDocument(graph))
    setRunning(true)
    setError(null)
    setLeanSource(null)
    try {
      const response = await fetch(`${apiBase}/validate`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: key,
      })
      const { rawBody, parsed } = await readBody(response)
      if (response.status === 422) {
        setResult({ key, ok: false, issues: [rejectedIssue(rejectionMessage(parsed))] })
        return
      }
      if (!response.ok) {
        const cause = rejectionMessage(parsed)
        const detail = cause === 'The topology was rejected.' ? rawBody.trim() : cause
        const message = detail ? `The API returned status ${response.status}.\n${detail}` : `The API returned status ${response.status}.`
        setResult({ key, ok: false, issues: [rejectedIssue(message)] })
        return
      }
      const body = parsed as ValidateResponse
      setResult({ key, ok: body.ok, issues: body.issues })
    } catch (cause) {
      setResult({ key, ok: false, issues: [rejectedIssue(cause instanceof Error ? cause.message : 'Could not reach the API.')] })
    } finally {
      setRunning(false)
    }
  }

  const handleCompile = async () => {
    if (!graph) return
    setRunning(true)
    setError(null)
    setLeanSource(null)
    try {
      const response = await fetch(`${apiBase}/compile`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(toTopologyDocument(graph)),
      })
      const { rawBody, parsed } = await readBody(response)
      if (response.status === 422) {
        setError(rejectionMessage(parsed))
        setDialogOpen(true)
        return
      }
      if (!response.ok) {
        const cause = rejectionMessage(parsed)
        const detail = cause === 'The topology was rejected.' ? rawBody.trim() : cause
        setError(detail ? `The API returned status ${response.status}.\n${detail}` : `The API returned status ${response.status}.`)
        setDialogOpen(true)
        return
      }
      const compiled = parsed as CompileResponse
      setLeanSource(compiled.lean_source)
      setDialogOpen(true)
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : 'Could not reach the API.')
      setDialogOpen(true)
    } finally {
      setRunning(false)
    }
  }

  const handleReset = () => {
    localStorage.removeItem('stormproof.playground.v1')
    window.location.reload()
  }

  return (
    <div className="app">
      <header className="topbar">
        <div><p className="eyebrow">StormProof · topology lab</p><h1>Topology playground</h1></div>
        <div className="topbar-actions">
          <button className="reset-button" type="button" onClick={handleReset}>Reset</button>
          {validated ? (
            <>
              <p className="validation-success" role="status">No obvious overload was found. Lean has not run.</p>
              <button ref={compileButtonRef} className="compile-ready" type="button" onClick={() => void handleCompile()} disabled={running || idle}>{running ? 'Compiling…' : 'Compile'}</button>
            </>
          ) : (
            <button type="button" onClick={() => void handleValidate()} disabled={running || idle}>{running ? 'Validating…' : 'Validate'}</button>
          )}
        </div>
      </header>
      {bannerIssues.length > 0 ? (
        <div className="validation-banner" role="status">
          {bannerIssues.map((issue) => <p key={`${issue.code}-${issue.message}`} className="error">{issue.message}</p>)}
        </div>
      ) : null}
      <main>
        <Playground issues={issues} onGraphChange={handleGraphChange} />
      </main>
      <CompileDialog
        open={dialogOpen}
        error={error}
        leanSource={leanSource}
        onClose={() => setDialogOpen(false)}
        onClosed={() => {
          setDialogOpen(false)
          compileButtonRef.current?.focus()
        }}
      />
    </div>
  )
}
