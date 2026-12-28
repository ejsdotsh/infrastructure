// SPDX-FileCopyrightText: 2025-present j. e.j. sahala <jejs@sahala.org>
//
// SPDX-License-Identifier: MPL-2.0

package schemas

// Pulumi
#StackConfig: {
	projectName: string & =~"^[a-z0-9-]+$"
	stackName:   "cloud" | "land"
}

#LoginMessage: "\n\n\t==========================================================================\n\n\t   WARNING! The use of this system is restricted to authorized users.\n\n\t   All information and communications on this system are subject\n\t   to review, monitoring, and recording at any time, without notice\n\t   or permission. Users should have no expectation of privacy.\n\n\t==========================================================================\n\n\t"

#LifecycleStatus: "planning" | "staging" | "active" | "inactive" | "decommissioned"
#NodeRole:        "fw" | "nas" | "sw" | "wap" | "web" | "ws"

#Node: {
	name!:       =~"^[a-z][a-z0-9-]*$"
	role!:       #NodeRole        // drives intent
	status!:     #LifecycleStatus // gates export inventory inclusion
	type?:       string           // physical | virtual | ...
	model?:      string
	platform?:   string           // alpine | debian | junos | openwrt
	os_version?: string | number
	created_at?: string           // future TODO - automagically added metadata
	mgmt_ip4?:   string           // ip4 address used by ASB / EJSB
	mgmt_ip6?:   string           // ip6 address used by ASB / EJSB
	tags:        [...string]
	ports: [string]: #Port // keyed by port name (eth0, enp2s0...)

	login_message?: #LoginMessage

	// // Per-role detail intent. Optional; present only when the role needs it.
	// fw?:  #Nftables
	// nas?: #Nas
	// sw?:  #JUNOS
	// wap?: #OpenWrt
	// web?: #Web

	...
}

#PortRole: "mgmt" | "access_host" | "access_host_lag" | "uplink"
#Speed:    "100M" | "1G" | "10G"

#Port: {
	name!:        string
	description!: string
	role!:        #PortRole // distinct from #NodeRole; drives intent
	mode?:        "access" | "trunk_all" | "trunk_none"
	speed?:       #Speed    // enum: 100M | 1G | 10G ...
	duplex?:      "half" | "full"
	parent?:      string    // bond member → bond name
	ip4?:         =~"^.+/[0-9]+$"
	ip6?:         =~"^.+/[0-9a-f:]+$"
	mac?:         =~"^[0-9a-f:]{17}$"
	transceiver?: {
		type:  string
		freq?: number
	}
	farend?: {node: #Node, port: #Port} // optional: port object refs
	tags:    [...string]
}

// A reference to a secret by name; resolved at build/apply time, never held here.
#SecretRef: {
	name!: string // e.g. "nas01.k0s_token"
	file?: string // which secrets file
	key?:  string // path within that file
}
