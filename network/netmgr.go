package network

import (
	"context"
	"fmt"
	"time"

	scrapligocli "github.com/scrapli/scrapligo/v2/cli"         //
	scrapligooptions "github.com/scrapli/scrapligo/v2/options" //
)

func netMgr() error {
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second) //
	defer cancel()

	opts := []scrapligooptions.Option{ //
		scrapligooptions.WithDefinitionFileOrName(scrapligocli.JuniperJunos),
		scrapligooptions.WithUsername("annar"),
		scrapligooptions.WithPassword("UNET_PASS"),
	}

	c, err := scrapligocli.NewCli( //
		"192.168.50.12",
		opts...,
	)
	if err != nil {
		panic(fmt.Sprintf("failed creating cli object, error: %v", err))
	}

	_, err = c.Open(ctx) //
	if err != nil {
		panic(err)
	}

	defer c.Close(ctx) //

	r, err := c.SendInput(ctx, "show version") //
	if err != nil {
		return err
	}

	fmt.Println(r.Result()) //

	return nil
}
