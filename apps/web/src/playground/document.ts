import type { components } from '../api/schema'
import type { BoltNode, PlaygroundGraph, PlaygroundNode, SpoutNode } from './types'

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
  'topo', 'topo_spec',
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

const isSpout = (node: PlaygroundNode): node is SpoutNode => node.type === 'spout'
const isBolt = (node: PlaygroundNode): node is BoltNode => node.type === 'bolt'

export const toTopologyDocument = (graph: PlaygroundGraph): components['schemas']['TopologyDocument'] => ({
  spouts: graph.nodes.filter(isSpout).map((node) => ({
    id: node.id,
    interval_ms: node.data.intervalMs,
  })),
  bolts: graph.nodes.filter(isBolt).map((node) => ({
    id: node.id,
    processing_time_ms: node.data.processingTimeMs,
    threads: node.data.threads,
    queue_capacity: node.data.queueCapacity,
  })),
  edges: graph.edges.map((edge) => ({
    id: edge.id,
    source: edge.source,
    target: edge.target,
    routing: edge.data?.routing === 'broadcast' ? 'broadcast' : 'choice',
  })),
})