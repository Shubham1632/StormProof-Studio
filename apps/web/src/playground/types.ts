import type { Edge, Node } from '@xyflow/react'

export interface SpoutData extends Record<string, unknown> {
  kind: 'spout'
  intervalMs: number
  issues?: string[]
}

export interface BoltData extends Record<string, unknown> {
  kind: 'bolt'
  processingTimeMs: number
  threads: number
  queueCapacity: number
  issues?: string[]
}

export type SpoutNode = Node<SpoutData, 'spout'>
export type BoltNode = Node<BoltData, 'bolt'>
export type PlaygroundNode = SpoutNode | BoltNode

export type PlaygroundEdge = Edge

export interface PlaygroundGraph {
  nodes: PlaygroundNode[]
  edges: PlaygroundEdge[]
}
