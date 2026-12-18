# Shortcuts for the compose stacks.
#   make config            validate every stack (needs each stack's .env)
#   make up STACK=compose/network
#   make ps | pull | down
# Without STACK, the target runs on every stack, including Immich.
.RECIPEPREFIX := >
STACKS := compose/network compose/ops compose/ops/homeassistant compose/media/jellyfin compose/media compose/media/books compose/files/immich compose/files/nextcloud compose/ai-agent compose/openbot
STACK ?=
dirs = $(if $(STACK),$(STACK),$(STACKS))

.PHONY: config up down pull ps update
config:
> @for d in $(dirs); do echo "== $$d"; (cd $$d && docker compose config -q) || exit 1; done
up:
> @for d in $(dirs); do echo "== $$d"; (cd $$d && docker compose up -d) || exit 1; done
down:
> @for d in $(dirs); do echo "== $$d"; (cd $$d && docker compose down) || exit 1; done
pull:
> @for d in $(dirs); do echo "== $$d"; (cd $$d && docker compose pull) || exit 1; done
ps:
> @for d in $(dirs); do echo "== $$d"; (cd $$d && docker compose ps) || exit 1; done
update:
> automation/scripts/update-stacks.sh $(STACK)
