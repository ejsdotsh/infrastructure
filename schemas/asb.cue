// SPDX-FileCopyrightText: 2025-present j. e.j. sahala <jejs@sahala.org>
//
// SPDX-License-Identifier: MPL-2.0

package schemas

import (
	"encoding/json"

	"github.com/ejsdotsh/infrastructure/configs/nodes"
)

// ansible-inventory --list shape, consumed by asb/lib/inventory/asb.py

// asb_data is the intermediate structure that gets serialized to JSON.
asb_data: {
	// hostvars: one entry per node.
	// CUE treats `_`-prefixed fields as hidden from export unless quoted.
	"_meta": {
		hostvars: {
			for h, n in nodes {
				"\(h)": n
			}
		}
	}
	groups: {
		for g in ["all", "fw", "nas", "sw", "wap", "web", "ws"] {
			"\(g)": [
				for h, n in nodes
				if n.status != "decommissioned" && (g == "all" || n.role == g) {
					n.name
				}
			]
		}
	}
}

// asb is the final compact JSON output.
asb: json.Compact(json.Marshal(asb_data))
