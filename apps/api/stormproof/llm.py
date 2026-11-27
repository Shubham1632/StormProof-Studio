def propose_proof(*_args: object, **_kwargs: object) -> str:
    """Later step: ask a local model for a Lean proof. The setup check does not call this."""
    raise NotImplementedError("LLM proof proposal is a later step.")
