// machines/web.go - a reusable machine component
package machines

import (
	"github.com/pulumi/pulumi/sdk/v3/go/pulumi"
)

// WebMachineArgs contains the arguments for the WebMachine component.
type WebMachineArgs struct {
	InstanceType string
}

// WebMachine is a reusable component that creates a webserver.
type WebMachine struct {
	pulumi.ResourceState

	DnsName  pulumi.StringOutput
	Provider string
}
