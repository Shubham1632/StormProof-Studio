import { useCallback, useEffect, useState, type DragEvent, type ReactNode } from 'react'
import { addEdge, Background, Controls, MiniMap, ReactFlow, useEdgesState, useNodesState, type Connection, type ReactFlowInstance } from '@xyflow/react'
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

interface PlaygroundProps {
  onGraphChange: (graph: PlaygroundGraph) => void
  resultPanel: ReactNode
}

export const Playground = ({ onGraphChange, resultPanel }: PlaygroundProps) => {
  const [nodes, setNodes, onNodesChange] = useNodesState<PlaygroundNode>(loadGraph().nodes)
  const [edges, setEdges, onEdgesChange] = useEdgesState<PlaygroundEdge>(loadGraph().edges)
  const [selectedNodeId, setSelectedNodeId] = useState<string>()
  const [selectedEdgeId, setSelectedEdgeId] = useState<string>()
  const [flow, setFlow] = useState<ReactFlowInstance<PlaygroundNode, PlaygroundEdge> | null>(null)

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

  const handleConnect = (connection: Connection) => setEdges((current) => addEdge({ ...connection, id: `${connection.source}-${connection.target}` }, current))
  const isValidConnection = (connection: Connection) => {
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
          nodes={nodes}
          edges={edges}
          nodeTypes={nodeTypes}
          onNodesChange={onNodesChange}
          onEdgesChange={onEdgesChange}
          onConnect={handleConnect}
          isValidConnection={isValidConnection}
          onSelectionChange={handleSelectionChange}
          fitView
          deleteKeyCode={['Backspace', 'Delete']}
          proOptions={{ hideAttribution: false }}
        >
          <Background color="#d6d0c7" gap={22} />
          <Controls />
          <MiniMap nodeColor={(node) => node.type === 'spout' ? '#a7c6ad' : '#d9b89a'} />
        </ReactFlow>
      </section>
      <aside className="side-panel">
        <Inspector node={selectedNode} edge={selectedEdge} onNodeChange={handleNodeEdit} onDeleteNode={handleDeleteNode} onDeleteEdge={(id) => { setEdges((current) => current.filter((edge) => edge.id !== id)); setSelectedEdgeId(undefined) }} nodeCount={nodes.length} edgeCount={edges.length} identifierError={selectedIdentifierErrors.join('\n')} />
        <div className="result-panel" aria-live="polite">{resultPanel}</div>
      </aside>
    </div>
  )
}

