package main

import (
	"context"
	"log"
	"os"
	"os/signal"
	"syscall"
)

func main() {
	log.SetFlags(0)
	if len(os.Args) > 1 && os.Args[1] != "migrate" && os.Args[1] != "serve" {
		if os.Args[1] == "operator-config" {
			os.Exit(runOperatorConfigCommand(os.Args[1:], os.Stdin, os.Stdout, os.Stderr, loadConfig))
		}
		os.Exit(runGoogleConfigCommand(os.Args[1:], os.Stdin, os.Stderr, loadConfig))
	}
	config, err := loadConfig()
	if err != nil {
		log.Fatal("Booking configuration is invalid: ", err)
	}
	if len(os.Args) > 1 && os.Args[1] == "migrate" {
		if err := migrateStore(config); err != nil {
			log.Fatal("Booking migration failed. Check the volume, key and bootstrap credential.")
		}
		return
	}
	if sha := os.Getenv("GIT_SHA"); sha != "" {
		revision = sha
	}
	app, err := newApp(config)
	if err != nil {
		log.Fatal("Booking storage could not be opened. Check the persistent volume and its encryption key.")
	}

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	log.Print("Booking service ready on public port 8081 and owner port 8082.")
	err = app.run(ctx)
	app.store.close()
	if err != nil {
		log.Fatal("Booking listener stopped unexpectedly.")
	}
}
