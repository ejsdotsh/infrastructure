// SPDX-FileCopyrightText: 2025-present j. e.j. sahala <jejs@sahala.org>
//
// SPDX-License-Identifier: MPL-2.0

package v1

#NAS: {
	zfs?: [...#ZfsPool]
	k8s?: #K8s
	shares?: [string]: #NasShare
	snapshots?: {
		enabled?:   bool
		schedule?:  string
		retention?: int
		recursive?: bool
	}
	replication?: {
		target_host?: string
		target_pool?: string
		schedule?:    string
	}
}

#ZfsPoolDevices: [string]

#ZfsPool: {
	name!:        string
	vdevs!:       [...{type: "mirror" | "raidz2" | "stripe" | "g2raid", devices: [...string]}]
	compression?: "lz4" | "zstd" | "gzip"
	ashift?:      int
	autotrim?:    bool
	datasets?: [string]: {mountpoint: string, compression?: string, recordsize?: int, atime?: bool}
}
#NasShare: {
	name!:                string
	path!:                string
	protocol?:            "nfs" | "smb" | "both"
	allowed_hosts?:       [...string]
	allowed_networks?:    [...string]
	read_only?:           bool
	samba_server_string?: string
}
