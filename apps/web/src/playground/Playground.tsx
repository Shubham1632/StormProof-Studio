import { useCallback, useEffect, useMemo, useState, type DragEvent } from 'react'
import { addEdge, Background, MiniMap, Panel, ReactFlow, useEdgesState, useNodesState, type Connection, type ReactFlowInstance } from '@xyflow/react'
import type { components } from '../api/schema'
import type { PlaygroundEdge, PlaygroundGraph, PlaygroundNode } from './types'
import { defaultNodeNumbers, validateIdentifiers } from './document'
import { loadGraph, saveGraph } from './storage'
import { SpoutNode } from './nodes/SpoutNode'
import { BoltNode } from './nodes/BoltNode'
import { Palette } from './Palette'
import { Inspector } from './Inspector'

const nodeTypes = { spout: SpoutNode, bolt: BoltNode }
const createId = (kind: 'spout' | 'bolt', nodes: PlaygroundNode[]) => {
  const prefix = kind === 'spout' ? 'spout' : 'bolt'
  let number = nodes.filter((node) => node.type === kind).length + 1
  while (nodes.some((node) => node.id === `${prefix}_${number}`)) number += 1
  return `${prefix}_${number}`
}

type ValidationIssue = components['schemas']['ValidationIssue']

interface PlaygroundProps {
  issues: ValidationIssue[]
  onGraphChange: (graph: PlaygroundGraph) => void
}

export const Playground = ({ issues, onGraphChange }: PlaygroundProps) => {
  const [nodes, setNodes, onNodesChange] = useNodesState<PlaygroundNode>(loadGraph().nodes)
  const [edges, setEdges, onEdgesChange] = useEdgesState<PlaygroundEdge>(loadGraph().edges)
  const [selectedNodeId, setSelectedNodeId] = useState<string>()
  const [selectedEdgeId, setSelectedEdgeId] = useState<string>()
  const [flow, setFlow] = useState<ReactFlowInstance<PlaygroundNode, PlaygroundEdge> | null>(null)
  const [interactive, setInteractive] = useState(true)

  useEffect(() => {
    const graph = { nodes, edges }
    saveGraph(graph)
    onGraphChange(graph)
  }, [edges, nodes, onGraphChange])

  const addNodeAt = useCallback((kind: 'spout' | 'bolt', position: { x: number; y: number }) => {
    const id = createId(kind, nodes)
    const node: PlaygroundNode = kind === 'spout'
      ? { id, type: 'spout', position, data: { kind: 'spout', intervalMs: defaultNodeNumbers.intervalMs } }
      : { id, type: 'bolt', position, data: { kind: 'bolt', processingTimeMs: defaultNodeNumbers.processingTimeMs, threads: defaultNodeNumbers.threads, queueCapacity: defaultNodeNumbers.queueCapacity } }
    setNodes((current) => [...current, node])
    setSelectedNodeId(id)
    setSelectedEdgeId(undefined)
  }, [nodes])

  const handleAdd = (kind: 'spout' | 'bolt') => {
    const center = flow?.screenToFlowPosition({ x: window.innerWidth / 2, y: window.innerHeight / 2 }) ?? { x: 100, y: 100 }
    addNodeAt(kind, { x: center.x + nodes.length * 24, y: center.y + nodes.length * 20 })
  }

  const handleDragStart = (event: DragEvent<HTMLButtonElement>, kind: 'spout' | 'bolt') => {
    event.dataTransfer.setData('application/stormproof-node', kind)
    event.dataTransfer.effectAllowed = 'move'
  }

  const handleDrop = (event: DragEvent<HTMLDivElement>) => {
    event.preventDefault()
    const kind = event.dataTransfer.getData('application/stormproof-node')
    if (kind !== 'spout' && kind !== 'bolt') return
    addNodeAt(kind, flow?.screenToFlowPosition({ x: event.clientX, y: event.clientY }) ?? { x: 100, y: 100 })
  }

  const handleConnect = (connection: Connection) => {
    if (!connection.source || !connection.target) return
    setEdges((current) => {
      const edge: PlaygroundEdge = { ...connection, source: connection.source, target: connection.target, id: `${connection.source}-${connection.target}` }
      return addEdge(edge, current)
    })
  }

  const isValidConnection = (connection: PlaygroundEdge | Connection) => {
    if (!connection.source || !connection.target || connection.source === connection.target) return false
    const target = nodes.find((node) => node.id === connection.target)
    if (target?.type !== 'bolt') return false
    return !edges.some((edge) => edge.source === connection.source && edge.target === connection.target)
  }

  const handleNodeEdit = (id: string, patch: Record<string, string | number>) => {
    if (typeof patch.id === 'string') {
      setEdges((currentEdges) => currentEdges.map((edge) => ({ ...edge, source: edge.source === id ? patch.id as string : edge.source, target: edge.target === id ? patch.id as string : edge.target })))
      setSelectedNodeId(patch.id)
    }
    setNodes((current) => current.map((node) => {
      if (node.id !== id) return node
      const { id: nextId, ...dataPatch } = patch
      return { ...node, ...(typeof nextId === 'string' ? { id: nextId } : {}), data: { ...node.data, ...dataPatch } } as PlaygroundNode
    }))
  }

  const handleDeleteNode = (id: string) => {
    setNodes((current) => current.filter((node) => node.id !== id))
    setEdges((current) => current.filter((edge) => edge.source !== id && edge.target !== id))
    setSelectedNodeId(undefined)
  }

  const handleSelectionChange = ({ nodes: selectedNodes, edges: selectedEdges }: { nodes: PlaygroundNode[]; edges: PlaygroundEdge[] }) => {
    setSelectedNodeId(selectedNodes[0]?.id)
    setSelectedEdgeId(selectedEdges[0]?.id)
  }

  const nodesForCanvas = useMemo(() => {
    const messages = new Map<string, string[]>()
    for (const issue of issues) {
      for (const id of issue.node_ids) {
        const current = messages.get(id)
        if (current) current.push(issue.message)
        else messages.set(id, [issue.message])
      }
    }
    if (messages.size === 0) return nodes
    return nodes.map((node): PlaygroundNode => {
      const nodeMessages = messages.get(node.id)
      if (!nodeMessages) return node
      if (node.type === 'bolt') return { ...node, data: { ...node.data, issues: nodeMessages } }
      return { ...node, data: { ...node.data, issues: nodeMessages } }
    })
  }, [issues, nodes])

  const selectedNode = nodes.find((node) => node.id === selectedNodeId)
  const selectedEdge = edges.find((edge) => edge.id === selectedEdgeId)
  const selectedIdentifierErrors = selectedNode ? validateIdentifiers({ nodes: [selectedNode], edges: [] }) : []
  if (selectedNode && nodes.filter((node) => node.id === selectedNode.id).length > 1) selectedIdentifierErrors.push(`${selectedNode.id} is used more than once`)
  return (
    <div className="playground-layout">
      <Palette onAdd={handleAdd} onDragStart={handleDragStart} />
      <section className="canvas" aria-label="Topology canvas" onDrop={handleDrop} onDragOver={(event) => event.preventDefault()}>
        <ReactFlow<PlaygroundNode, PlaygroundEdge>
          onInit={setFlow}
          nodes={nodesForCanvas}
          edges={edges}
          nodeTypes={nodeTypes}
          onNodesChange={onNodesChange}
          onEdgesChange={onEdgesChange}
          nodesDraggable={interactive}
          nodesConnectable={interactive}
          elementsSelectable={interactive}
          onConnect={handleConnect}
          isValidConnection={isValidConnection}
          onSelectionChange={handleSelectionChange}
          fitView
          deleteKeyCode={['Backspace', 'Delete']}
          proOptions={{ hideAttribution: false }}
        >
          <Background color="#d6d0c7" gap={22} />
          <Panel position="bottom-left" className="canvas-controls">
            <button type="button" aria-label="Zoom in" title="Zoom in" onClick={() => void flow?.zoomIn()}>
              <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="10.5" cy="10.5" r="6.5" /><path d="M10.5 7v7m-3.5-3.5h7M15.5 15.5 21 21" /></svg>
            </button>
            <button type="button" aria-label="Zoom out" title="Zoom out" onClick={() => void flow?.zoomOut()}>
              <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="10.5" cy="10.5" r="6.5" /><path d="M7 10.5h7m1.5 5 5.5 5.5" /></svg>
            </button>
            <button type="button" aria-label="Fit topology to view" title="Fit topology to view" onClick={() => void flow?.fitView()}>
              <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M8 3H3v5m13-5h5v5M3 16v5h5m13-5v5h-5" /></svg>
            </button>
            <button type="button" aria-label={interactive ? 'Lock canvas interactions' : 'Unlock canvas interactions'} title={interactive ? 'Lock canvas interactions' : 'Unlock canvas interactions'} aria-pressed={!interactive} onClick={() => setInteractive((current) => !current)}>
              <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="5" y="10" width="14" height="11" rx="2" /><path d={interactive ? 'M8 10V7a4 4 0 0 1 8 0v3' : 'M8 10V7a4 4 0 0 1 7-2'} /></svg>
            </button>
          </Panel>
          <MiniMap nodeColor={(node) => node.type === 'spout' ? '#a7c6ad' : '#d9b89a'} />
        </ReactFlow>
      </section>
      <aside className="side-panel">
        <Inspector node={selectedNode} edge={selectedEdge} onNodeChange={handleNodeEdit} onDeleteNode={handleDeleteNode} onDeleteEdge={(id) => { setEdges((current) => current.filter((edge) => edge.id !== id)); setSelectedEdgeId(undefined) }} nodeCount={nodes.length} edgeCount={edges.length} outgoingEdgeCount={selectedNode ? edges.filter((edge) => edge.source === selectedNode.id).length : 0} identifierError={selectedIdentifierErrors.join('\n')} />
      </aside>
    </div>
  )
}

