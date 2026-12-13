export interface GeneratedProofResponse {
  status: 'certified' | 'unproved' | 'invalid'
  message: string
  ok: boolean
  proof: string
  lean_source: string
  output: string
  record_id: number | null
}
