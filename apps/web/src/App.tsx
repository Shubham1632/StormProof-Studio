import { useState } from "react"
import { Background, Position, ReactFlow } from "@xyflow/react"
import "@xyflow/react/dist/style.css"
import type { components } from "./api/schema"
import { setupTopology } from "./setupTopology"

const apiBase = import.meta.env.VITE_API_URL ?? "http://localhost:8000"

const nodes = [
  {
    id: "sentences",
    position: { x: 40, y: 120 },
    data: { label: "Spout · sentences" },
    type: "input",
    sourcePosition: Position.Right,
  },
  {
    id: "split",
    position: { x: 340, y: 120 },
    data: { label: "Bolt · split" },
    type: "output",
    targetPosition: Position.Left,
  },
]

const edges = [
  {
    id: "sentences-split",
    source: "sentences",
    target: "split",
  },
]

type CheckResponse = components["schemas"]["CheckResponse"]

function rejectionMessage(body: unknown): string {
  if (typeof body !== "object" || body === null || !("detail" in body)) {
    return "The topology was rejected."
  }
  const detail = (body as { detail: unknown }).detail
  if (typeof detail === "string" && detail) {
    return detail
  }
  if (Array.isArray(detail)) {
    const messages = detail.flatMap((item) => {
      if (typeof item === "object" && item !== null && "msg" in item) {
        return [String((item as { msg: unknown }).msg)]
      }
      return []
    })
    if (messages.length > 0) {
      return messages.join("\n")
    }
  }
  return "The topology was rejected."
}

export default function App() {
  const [result, setResult] = useState<CheckResponse | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [running, setRunning] = useState(false)

  async function checkPipeline() {
    setRunning(true)
    setError(null)
    setResult(null)
    try {
      const response = await fetch(`${apiBase}/check`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(setupTopology),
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
      setError(cause instanceof Error ? cause.message : "Could not reach the API.")
    } finally {
      setRunning(false)
    }
  }

  return (
    <div className="app">
      <header className="topbar">
        <div>
          <p className="eyebrow">StormProof</p>
          <h1>Setup check</h1>
        </div>
        <button type="button" onClick={() => void checkPipeline()} disabled={running}>
          {running ? "Checking…" : "Check pipeline"}
        </button>
      </header>
      <main>
        <section className="canvas" aria-label="Fixed topology">
          <ReactFlow
            nodes={nodes}
            edges={edges}
            fitView
            nodesDraggable={false}
            nodesConnectable={false}
            elementsSelectable={false}
            panOnDrag
            proOptions={{ hideAttribution: false }}
          >
            <Background />
          </ReactFlow>
        </section>
        <aside className="result">
          <h2>Result</h2>
          {error ? <p className="error">{error}</p> : null}
          {result ? (
            <>
              <p className={result.ok ? "ok" : "error"}>{result.ok ? "Lean accepted the file." : "Lean rejected the file."}</p>
              <h3>Generated Lean</h3>
              <pre>{result.lean_source}</pre>
              <h3>Lean output</h3>
              <pre>{result.output || "(no output)"}</pre>
            </>
          ) : (
            <p className="hint">The canvas shows one fixed spout and bolt. Check pipeline sends that JSON through the compiler and Docker Lean.</p>
          )}
        </aside>
      </main>
    </div>
  )
}
