COMPOSE = docker compose -f srcs/docker-compose.yml

all: build up

build:
	$(COMPOSE) build

up:
	$(COMPOSE) up -d

down:
	$(COMPOSE) down

fclean:
	$(COMPOSE) down -v --remove-orphans
	docker system prune -af --volumes

logs:
	$(COMPOSE) logs -f

ps:
	$(COMPOSE) ps

re: fclean all

.PHONY: all build up down fclean re logs ps
