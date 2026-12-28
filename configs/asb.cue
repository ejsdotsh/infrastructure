// SPDX-FileCopyrightText: 2025-present j. e.j. sahala <jejs@sahala.org>
//
// SPDX-License-Identifier: MPL-2.0

package configs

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
				"\(h)": n & {
					// Add Ansible-specific variables
					ansible_host:                 n.mgmt_ip4 // || n.mgmt_ip6
					ansible_ssh_private_key_file: "{{ vault_ssh_key }}"
					ansible_username:             "{{ vault_ansible_user }}"
				}
			}
		}
	}

	// groups are manually mapped, for now
	groups: {
		"all": [
			for h, n in nodes
			if n.status != "decommissioned" {
				n.name
			}
		]
		"fw": [
			for h, n in nodes
			if n.status != "decommissioned" && n.role == "ufw" {
				n.name
			}
		]
		"nas": [
			for h, n in nodes
			if n.status != "decommissioned" && n.role == "upn" {
				n.name
			}
		]
		"sw": [
			for h, n in nodes
			if n.status != "decommissioned" && n.role == "usw" {
				n.name
			}
		]
		"wap": [
			for h, n in nodes
			if n.status != "decommissioned" && n.role == "uap" {
				n.name
			}
		]
		"web": [
			for h, n in nodes
			if n.status != "decommissioned" && n.role == "uvw" {
				n.name
			}
		]
		"ws": [
			for h, n in nodes
			if n.status != "decommissioned" && n.role == "upg" {
				n.name
			}
		]
	}
}

// asb is the final compact JSON output.
asb: json.Compact(json.Marshal(asb_data))
