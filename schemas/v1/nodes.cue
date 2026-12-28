// SPDX-FileCopyrightText: 2025-present j. e.j. sahala <jejs@sahala.org>
//
// SPDX-License-Identifier: MPL-2.0

package v1

import "net"

// NodeRole is currently a three-letter acronym that is used to generate the
// intent data for a Node. Beginning with 'u', for unicorns. If the second
// letter is 'p' or 'v', it is a physical or virtual system, respectively.
//     upn: physical NAS (and applications)
//     uvw: virtual web(app) server
//     upg: gaming machine
//     upl: laptop
// Network devices tend to use both letters to identify the role...
//     uap: wireless AP
//     ufw: firewall
//     usw: switch
#NodeRole: "ufw" | "upn" | "usw" | "uap" | "uvw" | "upg" | "upl"

// LifecycleStatus gates export inventory inclusion
#LifecycleStatus: "planning" | "staging" | "active" | "inactive" | "decommissioned"

#Node: {
	name!:            net.FQDN
	role!:            #NodeRole
	status!:          #LifecycleStatus
	type?:            string  // physical | virtual | ... redundant?
	model?:           string
	os_name?:         string  // alpine | debian | junos | openwrt
	os_version?:      string | number
	created_at?:      string  // future TODO - automagically added metadata
	mgmt_ip4:         net.#IP // ip4 address used by ASB / EJSB
	mgmt_ip6?:        net.#IP // ip6 address used by ASB / EJSB
	tags:             [...string]
	system_timezone?: string | "UTC"
	login_message:    #LoginMessage

	ports: [string]: #Port // keyed by port name (eth0, enp2s0, ...)

	// Per-role intent; present only when the role needs it.
	ufw?: #UFW
	upn?: #NAS
	usw?: #USW
	uap?: #WAP
	uvw?: #WebServer

	k8s?: #K8s

	...
}
