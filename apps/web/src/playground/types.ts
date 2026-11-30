import type { Edge, Node } from '@xyflow/react'

export interface SpoutData extends Record<string, unknown> {
  kind: 'spout'
  intervalMs: number
}

export interface BoltData extends Record<string, unknown> {
  kind: 'bolt'
  processingTimeMs: number
  threads: number
  queueCapacity: number
}

export type SpoutNode = Node<SpoutData, 'spout'>
export type BoltNode = Node<BoltData, 'bolt'>
export type PlaygroundNode = SpoutNode | BoltNode

export type RoutingMode = 'choice' | 'broadcast'

export interface EdgeRoutingData extends Record<string, unknown> {
  routing: RoutingMode
}

export type PlaygroundEdge = Edge<EdgeRoutingData>

export const edgeWithRouting = (edge: PlaygroundEdge, mode: RoutingMode): PlaygroundEdge => ({
  ...edge,
  data: { ...edge.data, routing: mode },
  label: mode,
})

export const normalizeOutgoingRouting = (edges: PlaygroundEdge[]): PlaygroundEdge[] => {
  const routingBySource = new Map<string, RoutingMode>()
  return edges.map((edge) => {
    const existingMode = edge.data?.routing
    const mode = routingBySource.get(edge.source) ?? (existingMode === 'broadcast' ? 'broadcast' : 'choice')
    routingBySource.set(edge.source, mode)
    return edgeWithRouting(edge, mode)
  })
}

export interface PlaygroundGraph {
  nodes: PlaygroundNode[]
  edges: PlaygroundEdge[]
}
