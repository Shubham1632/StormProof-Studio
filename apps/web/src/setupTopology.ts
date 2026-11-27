import type { components } from "./api/schema"

export const setupTopology: components["schemas"]["TopologyDocument"] = {
  spouts: [{ id: "sentences" }],
  bolts: [{ id: "split" }],
  edges: [{ id: "sentences-split", source: "sentences", target: "split" }],
}
