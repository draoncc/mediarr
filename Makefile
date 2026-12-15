export UID := $(shell id -u)
export GID := $(shell id -g)
export TZ  := $(shell ./timezone.sh)

ifneq (,$(wildcard ./.env))
    include .env
    export
endif

define DOTENV
BASE_DOMAIN=$(BASE_DOMAIN)
MEDIA_DIR=$(MEDIA_DIR)
PERSISTENCE_DIR=$(PERSISTENCE_DIR)

SEERR_API_KEY=$(shell LC_ALL=C tr -dc 'a-f0-9' </dev/urandom | head -c 32)
RADARR_API_KEY=$(shell LC_ALL=C tr -dc 'a-f0-9' </dev/urandom | head -c 32)
SONARR_API_KEY=$(shell LC_ALL=C tr -dc 'a-f0-9' </dev/urandom | head -c 32)
PROWLARR_API_KEY=$(shell LC_ALL=C tr -dc 'a-f0-9' </dev/urandom | head -c 32)
QBIT_API_KEY=qbt_$(shell LC_ALL=C tr -dc 'A-Za-z0-9' </dev/urandom | head -c 28)

PIA_USERNAME=
PIA_PASSWORD=

TELEGRAM_BOT_TOKEN=
TELEGRAM_CHAT_ID=
endef
export DOTENV

init:
ifeq (,$(wildcard .env))
	$(eval BASE_DOMAIN ?= $(shell read -p "Base domain: " pwd; echo $$pwd))
	$(eval MEDIA_DIR ?= $(shell read -p "Media directory: " pwd; echo $$pwd))
	$(eval PERSISTENCE_DIR ?= $(shell read -p "Persistence directory: " pwd; echo $$pwd))

    export $(DOTENV)
    @printf '%s\n' "$$DOTENV" > .env

	@mkdir -p $(PERSISTENCE_DIR)/configarr
	@mkdir -p $(PERSISTENCE_DIR)/flaresolverr
	@mkdir -p $(PERSISTENCE_DIR)/gluetun
	# @mkdir -p $(PERSISTENCE_DIR)/plex
	@mkdir -p $(PERSISTENCE_DIR)/prowlarr
	@mkdir -p $(PERSISTENCE_DIR)/qbittorrent
	@mkdir -p $(PERSISTENCE_DIR)/radarr
	@mkdir -p $(PERSISTENCE_DIR)/seerr
	@mkdir -p $(PERSISTENCE_DIR)/sonarr

	@mkdir -p $(MEDIA_DIR)/torrents/complete
	@mkdir -p $(MEDIA_DIR)/torrents/incomplete
	@mkdir -p $(MEDIA_DIR)/media/movies
	@mkdir -p $(MEDIA_DIR)/media/music
	@mkdir -p $(MEDIA_DIR)/media/tv

	$(info Initial setup complete; amend missing configuration in .env before continuing)
endif

up:
	podman compose up -d

down:
	podman compose down

recreate:
	podman compose up -d --force-recreate

configure:
	podman compose run --rm configarr
