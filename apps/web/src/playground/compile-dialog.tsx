import { useEffect, useRef, type MouseEvent } from 'react'

interface CompileDialogProps {
  error: string | null
  leanSource: string | null
  onClose: () => void
  onClosed: () => void
  open: boolean
}

export const CompileDialog = ({ error, leanSource, onClose, onClosed, open }: CompileDialogProps) => {
  const dialogRef = useRef<HTMLDialogElement>(null)
  const title = error ? 'Compile failed' : 'Compiled Lean'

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
      {error ? <p className="error compile-dialog-error">{error}</p> : <pre>{leanSource}</pre>}
      <div className="compile-dialog-footer">
        <button type="button" onClick={onClose}>Close</button>
      </div>
    </dialog>
  )
}
