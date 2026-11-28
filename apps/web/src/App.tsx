import { useCallback, useState } from 'react'
import type { components } from './api/schema'
import { hasSupportedCheckShape, toTopologyDocument, validateIdentifiers } from './playground/document'
import { Playground } from './playground/Playground'
import type { PlaygroundGraph } from './playground/types'

const apiBase = import.meta.env.VITE_API_URL ?? 'http://localhost:8000'
type CheckResponse = components['schemas']['CheckResponse']

const rejectionMessage = (body: unknown): string => {
  if (typeof body !== 'object' || body === null || !('detail' in body)) return 'The topology was rejected.'
  const detail = (body as { detail: unknown }).detail
  if (typeof detail === 'string' && detail) return detail
  if (Array.isArray(detail)) {
    const messages = detail.flatMap((item) => typeof item === 'object' && item !== null && 'msg' in item ? [String((item as { msg: unknown }).msg)] : [])
    if (messages.length > 0) return messages.join('\n')
  }
  return 'The topology was rejected.'
}

export default function App() {
  const [graph, setGraph] = useState<PlaygroundGraph>()
  const [result, setResult] = useState<CheckResponse | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [running, setRunning] = useState(false)
  const handleGraphChange = useCallback((nextGraph: PlaygroundGraph) => setGraph(nextGraph), [])

  const handleCheck = async () => {
    if (!graph) return
    const identifierErrors = validateIdentifiers(graph)
    if (identifierErrors.length > 0) {
      setError(identifierErrors.join('\n'))
      setResult(null)
      return
    }
    if (!hasSupportedCheckShape(graph)) {
      setError('The setup check currently accepts one spout, one bolt, and one spout-to-bolt connection.')
      setResult(null)
      return
    }
    setRunning(true)
    setError(null)
    setResult(null)
    try {
      const response = await fetch(`${apiBase}/check`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(toTopologyDocument(graph)),
      })
      if (response.status === 422) {
        setError(rejectionMessage(await response.json()))
        return
      }
      if (!response.ok) {
        setError(`The API returned status ${response.status}.`)
        return
      }
      setResult((await response.json()) as CheckResponse)
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : 'Could not reach the API.')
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
          <button type="button" onClick={() => void handleCheck()} disabled={running || !graph || graph.nodes.length === 0}>{running ? 'Checking…' : 'Check pipeline'}</button>
        </div>
      </header>
      <main>
        <Playground onGraphChange={handleGraphChange} resultPanel={<>
          <h2>Pipeline check</h2>
          {error ? <p className="error">{error}</p> : null}
          {result ? <>
            <p className={result.ok ? 'ok' : 'error'}>{result.ok ? 'Lean accepted the file.' : 'Lean rejected the file.'}</p>
            <h3>Generated Lean</h3><pre>{result.lean_source}</pre>
            <h3>Lean output</h3><pre>{result.output || '(no output)'}</pre>
          </> : <p className="hint">Check the current graph with the setup API. Node timing and queue settings are saved locally.</p>}
        </>} />
      </main>
    </div>
  )
}
