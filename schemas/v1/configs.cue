// SPDX-FileCopyrightText: 2025-present j. e.j. sahala <jejs@sahala.org>
//
// SPDX-License-Identifier: MPL-2.0

package v1

import "net"

// Site is a container
#Site: {
	name:      net.FQDN
	building?: #Building
	floor?:    #Floor
	rack?:     #Rack
	room?:     #Room

	...
}

#Building: {}
#Floor:    {}
#Room:     {}
#Rack:     {}
