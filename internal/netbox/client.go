// SPDX-FileCopyrightText: 2025 e.j. sahala <ej@saha.la>
//
// SPDX-License-Identifier: Apache-2.0

// Package netbox is for managing Netbox resources using Go-Resty as a
// thin-wrapper around some API endpoints.
package netbox

import (
	"fmt"
	"os"
	"strings"

	"resty.dev/v3"
)

// DNSDomain holds a domain.
type DNSDomain struct {
	ID   int    `json:"id"`
	Name string `json:"name"`
}

// DNSRecord is a DNS record.
type DNSRecord struct {
	ID       int    `json:"id"`                 // this is the pulumi ID
	Type     string `json:"type"`               // A, CNAME, MX, TXT, etc
	Name     string `json:"name"`               // name of the record
	Value    string `json:"value"`              // value / target / content
	TTL      int    `json:"ttl,omitempty"`      // TTL
	Priority *int   `json:"priority,omitempty"` // for MX
	ZoneID   int    `json:"zoneid"`             // this might be the pulumi ID
}

// IPAddress is a type for both IPv4 and IPv6
type IPAddress struct {
	ID           int                    `json:"id"`
	Address      string                 `json:"address"` // e.g. "203.0.113.10/32"
	Status       string                 `json:"status"`  // "active", "reserved", …
	Tags         []string               `json:"tags"`    // expects tags like "provider=linode"
	CustomFields map[string]interface{} `json:"custom_fields,omitempty"`
}

// Client is struct with a pointer to a Resty client.
type Client struct {
	rc *resty.Client
}

// NewClient returns a new Resty client using the NETBOX_URL and NETBOX_TOKEN
// environment variables.
func NewClient() *Client {
	// If either environment variable isn't available here, something is wrong.
	baseURL := strings.TrimRight(os.Getenv("NETBOX_URL"), "/")
	if baseURL == "" {
		panic("unable to read NETBOX_URL")
	}
	token := os.Getenv("NETBOX_TOKEN")
	if token == "" {
		panic("unable to read NETBOX_TOKEN")
	}

	rc := resty.New().
		SetBaseURL(baseURL).
		SetHeader("Authorization", fmt.Sprintf("Token %s", token)).
		SetHeader("Accept", "application/json").
		SetHeader("Content-Type", "application/json").
		SetRetryCount(3).
		AddRetryConditions(
			func(r *resty.Response, err error) bool {
				// Retry on 5XX or network errors
				return r.IsError() && r.StatusCode() >= 500
			},
		)
	if os.Getenv("NETBOX_DEBUG") == "true" {
		rc.SetDebug(true)
	}

	return &Client{rc: rc}
}

// GetDomains retrieves all of the
