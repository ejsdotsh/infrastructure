// SPDX-FileCopyrightText: 2025-present j. e.j. sahala <jejs@sahala.org>
//
// SPDX-License-Identifier: MPL-2.0

package nodes

import (
	"github.com/ejsdotsh/infrastructure/schemas/v1"
)

web01: v1.#Node & {
	name:          "herd01"
	status:        "planning"
	role:          "uvw"
	type:          "virtual"
	os_name:       "debian"
	os_version:    13
	login_message: v1.#LoginMessage
	provider:      "do"
	mgmt_ip4:      "173.255.192.93"
}
