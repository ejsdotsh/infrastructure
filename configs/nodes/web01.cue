// SPDX-FileCopyrightText: 2025-present j. e.j. sahala <jejs@sahala.org>
//
// SPDX-License-Identifier: MPL-2.0

package nodes

import (
	"github.com/ejsdotsh/infrastructure/schemas"
)

web01: schemas.#Node & {
	name:          "herd01"
	status:        "active"
	role:          "web"
	type:          "virtual"
	platform:      "debian"
	os_version:    13
	login_message: schemas.#LoginMessage
	provider:      "do"
	// ansible_user: svc_account_user
}
