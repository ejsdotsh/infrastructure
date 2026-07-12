// SPDX-FileCopyrightText: 2025 e.j. sahala <ej@saha.la>
//
// SPDX-License-Identifier: Apache-2.0

// Package main provides an OPNsense API client using Go-Resty.
package main

import (
	"crypto/tls"
	"fmt"
	"os"
	"strings"

	"resty.dev/v3"
)

// Client is struct with a pointer to a Resty client.
type Client struct {
	rc *resty.Client
}

// NewClient creates a new Resty client using the OPN_URL, OPN_KEY, and
// OPN_TOKEN environment variables.
func NewClient() *Client {
	// If any environment variable isn't available here, something is wrong.
	baseURL := strings.TrimRight(os.Getenv("OPN_URL"), "/")
	if baseURL == "" {
		panic("unable to read OPN_URL")
	}
	opnKey := os.Getenv("OPN_KEY")
	if opnKey == "" {
		panic("unable to read OPN_KEY")
	}
	opnToken := os.Getenv("OPN_TOKEN")
	if opnToken == "" {
		panic("unable to read OPN_TOKEN")
	}

	// instantiate a new client, ignore self-signed/invalid certs
	rc := resty.New().
		SetTLSClientConfig(&tls.Config{InsecureSkipVerify: true}).
		SetBaseURL(baseURL).
		SetBasicAuth(opnKey, opnToken).
		SetHeader("Accept", "application/json").
		SetRetryCount(3).
		AddRetryConditions(
			func(r *resty.Response, err error) bool {
				// Retry on 5XX or network errors
				return r.IsError() && r.StatusCode() >= 500
			},
		)

	return &Client{rc: rc}
}

func main() {
	client := NewClient()
	defer client.rc.Close()

	// res, err := client.rc.R().Get("/diagnostics/system/systemInformation")
	res, err := client.rc.R().Get("/diagnostics/interface/get_interface_statistics")

	if err != nil {
		fmt.Printf("Error: %v\n", err)
		return
	}

	fmt.Printf("Status: %s\n", res.Status())
	fmt.Printf("Body: %s\n", res.String())
}
