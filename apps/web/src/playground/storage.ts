import { seedGraph } from './document'
import type { PlaygroundGraph } from './types'

const storageKey = 'stormproof.playground.v1'

export const loadGraph = (): PlaygroundGraph => {
  try {
    const value: unknown = JSON.parse(localStorage.getItem(storageKey) ?? 'null')
    if (typeof value !== 'object' || value === null || !('nodes' in value) || !('edges' in value)) return seedGraph
    const graph = value as PlaygroundGraph
    if (!Array.isArray(graph.nodes) || !Array.isArray(graph.edges)) return seedGraph
    if (graph.nodes.some((node) => {
      if (!node || typeof node.id !== 'string' || !node.position || !Number.isFinite(node.position.x) || !Number.isFinite(node.position.y) || !node.data) return true
      if (node.type === 'spout') return node.data.kind !== 'spout' || !Number.isInteger(node.data.intervalMs) || node.data.intervalMs < 1
      if (node.type === 'bolt') return node.data.kind !== 'bolt' || !Number.isInteger(node.data.processingTimeMs) || node.data.processingTimeMs < 1 || !Number.isInteger(node.data.threads) || node.data.threads < 1 || !Number.isInteger(node.data.queueCapacity) || node.data.queueCapacity < 1
      return true
    })) return seedGraph
    const nodeIds = new Set(graph.nodes.map((node) => node.id))
    if (graph.edges.some((edge) => !edge || typeof edge.id !== 'string' || typeof edge.source !== 'string' || typeof edge.target !== 'string' || !nodeIds.has(edge.source) || !nodeIds.has(edge.target))) return seedGraph
    return {
      ...graph,
      edges: graph.edges.map((edge) => {
        const savedEdge = { ...edge }
        delete savedEdge.label
        if (savedEdge.data) {
          savedEdge.data = { ...savedEdge.data }
          delete savedEdge.data.routing
          if (Object.keys(savedEdge.data).length === 0) delete savedEdge.data
        }
        return savedEdge
      }),
    }
  } catch {
    return seedGraph
  }
}

export const saveGraph = (graph: PlaygroundGraph): void => {
  localStorage.setItem(storageKey, JSON.stringify(graph))
}
