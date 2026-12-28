// SPDX-FileCopyrightText: 2025-present j. e.j. sahala <jejs@sahala.org>
//
// SPDX-License-Identifier: MPL-2.0

package v1

// A reference to a secret by name; resolved at build/apply time, never held here.
#SecretRef: {
	name!: string // e.g. "nas01.k0s_token"
	file?: string // which secrets file
	key?:  string // path within that file
}

#UFW: {}

#Nftables: {
	// implied default: family inet, table "filter"
	table?: [...#NftTable]
}
#NftTable: {
	name!:   string
	family?: "ip" | "ip6" | "inet" | "bridge" | "arp"
	chains: [string]: #NftChain
}
#NftChain: {
	type?:   "filter" | "nat" | "route" | "hook"
	hooks?:  [...{hook: "pre-routing" | "input" | "forward" | "output" | "post-routing", priority: int}]
	policy?: "accept" | "drop"
	rules:   [...#NftRule]
}
#NftRule: {
	op!: "accept" | "drop" | "reject" | "log" | "ct" | "nat" | "jump" | "counter"
	match?: {
		ip_proto?: string
		ip_saddr?: string
		ip_daddr?: string
		dport?:    int | string
		sport?:    int | string
		iif?:      string
		oif?:      string
		state?:    [...string] // "new" "established" ...
	}
	target?: string
}
