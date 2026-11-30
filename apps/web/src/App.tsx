import { useCallback, useRef, useState } from 'react'
import type { components } from './api/schema'
import { toTopologyDocument, validateIdentifiers } from './playground/document'
import { Playground } from './playground/Playground'
import { CompileDialog } from './playground/compile-dialog'
import type { PlaygroundGraph } from './playground/types'

const apiBase = import.meta.env.VITE_API_URL ?? 'http://localhost:8000'
type CompileResponse = components['schemas']['CompileResponse']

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

export default function App() {
  const [graph, setGraph] = useState<PlaygroundGraph>()
  const [leanSource, setLeanSource] = useState<string | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [running, setRunning] = useState(false)
  const [dialogOpen, setDialogOpen] = useState(false)
  const compileButtonRef = useRef<HTMLButtonElement>(null)
  const handleGraphChange = useCallback((nextGraph: PlaygroundGraph) => setGraph(nextGraph), [])

  const handleCompile = async () => {
    if (!graph) return
    const identifierErrors = validateIdentifiers(graph)
    if (identifierErrors.length > 0) {
      setError(identifierErrors.join('\n'))
      setLeanSource(null)
      setDialogOpen(true)
      return
    }
    setRunning(true)
    setError(null)
    setLeanSource(null)
    try {
      const url = `${apiBase}/compile`
      const response = await fetch(url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(toTopologyDocument(graph)),
      })
      const rawBody = await response.text()
      let parsed: unknown = null
      try {
        parsed = rawBody ? JSON.parse(rawBody) : null
      } catch {
        parsed = null
      }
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
      const result = parsed as CompileResponse
      setLeanSource(result.lean_source)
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
          <button ref={compileButtonRef} type="button" onClick={() => void handleCompile()} disabled={running || !graph || graph.nodes.length === 0}>{running ? 'Compiling…' : 'Compile'}</button>
        </div>
      </header>
      <main>
        <Playground onGraphChange={handleGraphChange} />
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
