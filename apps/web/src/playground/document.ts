import type { components } from '../api/schema'
import type { PlaygroundGraph } from './types'

export const defaultNodeNumbers = {
  intervalMs: 100,
  processingTimeMs: 50,
  threads: 1,
  queueCapacity: 10,
}

export const seedGraph: PlaygroundGraph = {
  nodes: [
    { id: 'sentences', type: 'spout', position: { x: 40, y: 120 }, data: { kind: 'spout', intervalMs: 100 } },
    { id: 'split', type: 'bolt', position: { x: 340, y: 120 }, data: { kind: 'bolt', processingTimeMs: 50, threads: 1, queueCapacity: 10 } },
  ],
  edges: [{ id: 'sentences-split', source: 'sentences', target: 'split', data: { routing: 'choice' }, label: 'choice' }],
}

const leanKeywords = new Set([
  'abbrev', 'and', 'at', 'attribute', 'axiom', 'break', 'by', 'catch', 'class', 'continue', 'def', 'do', 'else', 'end', 'example', 'export', 'false', 'finally', 'for', 'from', 'fun', 'have', 'if', 'import', 'in', 'inductive', 'initialize', 'instance', 'let', 'lemma', 'match', 'mutual', 'namespace', 'noncomputable', 'not', 'opaque', 'open', 'or', 'partial', 'private', 'protected', 'return', 'section', 'set_option', 'show', 'sorry', 'structure', 'theorem', 'then', 'throw', 'true', 'try', 'universe', 'unless', 'unsafe', 'variable', 'where', 'with',
  'topo', 'topo_spout', 'topo_bolt',
])

export const validateIdentifiers = (graph: PlaygroundGraph): string[] => {
  const errors: string[] = []
  const seen = new Set<string>()
  for (const node of graph.nodes) {
    if (!/^[A-Za-z][A-Za-z0-9_]*$/.test(node.id)) errors.push(`${node.id || '(empty id)'} is not a valid Lean identifier`)
    else if (leanKeywords.has(node.id)) errors.push(`${node.id} is reserved in the generated Lean file`)
    if (seen.has(node.id)) errors.push(`${node.id} is used more than once`)
    seen.add(node.id)
  }
  return errors
}

export const toTopologyDocument = (graph: PlaygroundGraph): components['schemas']['TopologyDocument'] => ({
  spouts: graph.nodes.filter((node) => node.type === 'spout').map(({ id }) => ({ id })),
  bolts: graph.nodes.filter((node) => node.type === 'bolt').map(({ id }) => ({ id })),
  edges: graph.edges.map(({ id, source, target }) => ({ id, source, target })),
})

export const hasSupportedCheckShape = (graph: PlaygroundGraph): boolean =>
  graph.nodes.filter((node) => node.type === 'spout').length === 1 &&
  graph.nodes.filter((node) => node.type === 'bolt').length === 1 &&
  graph.edges.length === 1 &&
  graph.edges[0].source === graph.nodes.find((node) => node.type === 'spout')?.id &&
  graph.edges[0].target === graph.nodes.find((node) => node.type === 'bolt')?.id
