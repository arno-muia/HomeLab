#!/bin/bash

docker compose -f /srv/docker/stacks/portainer/compose.yaml pull
docker compose -f /srv/docker/stacks/portainer/compose.yaml up -d

docker compose -f /srv/docker/stacks/core/caddy/compose.yaml pull
docker compose -f /srv/docker/stacks/core/caddy/compose.yaml up -d
