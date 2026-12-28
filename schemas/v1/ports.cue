// SPDX-FileCopyrightText: 2025-present j. e.j. sahala <jejs@sahala.org>
//
// SPDX-License-Identifier: MPL-2.0

package v1

import "net"

#PortRole: "mgmt" | "access_host" | "access_host_lag" | "access_host_lag_member" | "uplink" | "fw_lan" |
	"fw_lan_member" | "fw_wan" | "access_host_poe" | "unused"
#PortSpeed: "100M" | "1G" | "10G" | "40G"

#Port: {
	name!:        string
	description!: string
	role!:        #PortRole  // distinct from #NodeRole; drives intent
	mode?:        "access" | "trunk_all" | "trunk_none"
	speed?:       #PortSpeed // enum: 100M | 1G | 10G ...
	duplex?:      "half" | "full"
	parent?:      string     // bond member → bond name
	ip4?:         net.#CIDR
	ip6?:         net.#CIDR
	mac?:         =~"^[0-9a-f:]{17}$"
	transceiver?: {
		type:  string
		freq?: number
	}
	farend?:        {node: #Node, port: #Port} // optional: port object refs
	tags:           [...string]
	untagged_vlan?: string
	tagged_vlans?:  [...string]
}
