import { useEffect, useRef, type MouseEvent } from 'react'
import type { components } from '../api/schema'
import type { GeneratedProofResponse } from '../api/types'

type CheckResponse = components['schemas']['CheckResponse']
type ResultResponse = CheckResponse | GeneratedProofResponse

interface CompileDialogProps {
  check: ResultResponse | null
  error: string | null
  onClose: () => void
  onClosed: () => void
  open: boolean
}

const statusTitle: Record<ResultResponse['status'], string> = {
  certified: 'Certified',
  open: 'Open',
  unsupported: 'Unsupported',
  error: 'Check failed',
  unproved: 'Unproved',
  invalid: 'Lean check failed',
}

export const CompileDialog = ({ check, error, onClose, onClosed, open }: CompileDialogProps) => {
  const dialogRef = useRef<HTMLDialogElement>(null)
  const title = error ? 'Generation failed' : check ? statusTitle[check.status] : 'Generated Lean'

  useEffect(() => {
    const dialog = dialogRef.current
    if (!dialog) return
    if (open && !dialog.open) dialog.showModal()
    if (!open && dialog.open) dialog.close()
  }, [open])

  const handleBackdropClick = (event: MouseEvent<HTMLDialogElement>) => {
    if (event.target === event.currentTarget) onClose()
  }

  return (
    <dialog
      ref={dialogRef}
      className="compile-dialog"
      aria-labelledby="compile-dialog-title"
      onClick={handleBackdropClick}
      onClose={onClosed}
    >
      <div className="compile-dialog-header">
        <h2 id="compile-dialog-title">{title}</h2>
        <button className="compile-dialog-close" type="button" onClick={onClose} aria-label="Close compile result">×</button>
      </div>
      {error ? <p className="error compile-dialog-error">{error}</p> : check ? (
        <div className="compile-dialog-body">
          <p className={`check-status check-status-${check.status}`} role="status">{statusTitle[check.status]}</p>
          <p className="check-message">{check.message}</p>
          {'proof' in check && check.record_id != null ? (
            <p className="check-message">Saved as run {check.record_id} in var/runs/generations.sql</p>
          ) : null}
          <h3>{'proof' in check ? 'Generated theorem' : 'Checked file'}</h3>
          <pre>{check.lean_source}</pre>
          {check.output ? (
            <>
              <h3>Lean output</h3>
              <pre>{check.output}</pre>
            </>
          ) : null}
        </div>
      ) : null}
      <div className="compile-dialog-footer">
        <button type="button" onClick={onClose}>Close</button>
      </div>
    </dialog>
  )
}
