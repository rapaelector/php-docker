i = app
APP_NAME = app
APP_COMPOSE_APPLY = compose.sps.php-fpm.yaml

DOCKER_COMPOSE  = docker compose -f $(APP_COMPOSE_APPLY)
DOCKER_COMPOSE_BASE  = docker compose
DOCKER          = docker

SYMFONY_WORKDIR	= --working-dir=/var/www/html/

PHP_CLI         = php
COMPOSER_PATH   = /usr/local/bin/composer

EXEC_PHP	    = $(DOCKER_COMPOSE) exec -ti $(i)
EXEC_ANT	    = $(DOCKER_COMPOSE) exec -T ant
EXEC_PHP_ROOT   = $(DOCKER_COMPOSE) exec --user root:root -ti $(i)

PHPCS_CLI       = /composer/vendor/bin/php-cs-fixer
PHP_CLI         := $(PHP_CLI) -d memory_limit=4G
EXEC_PHPCS	    = $(EXEC_PHP) \
				  $(PHP_CLI) \
				  $(PHPCS_CLI) \
				  fix --ansi --no-interaction --diff \
				  --config=.php-cs-fixer.dist.php

SYMFONY         = $(EXEC_PHP) $(PHP_CLI) bin/console
COMPOSER        = $(EXEC_PHP) $(PHP_CLI) $(COMPOSER_PATH) --ansi $(SYMFONY_WORKDIR)

COM_COLOR       = \033[0;35m
OBJ_COLOR       = \033[0;36m
OK_COLOR        = \033[0;32m
ERROR_COLOR     = \033[0;31m
WARN_COLOR      = \033[0;33m
NO_COLOR        = \033[m

PWD             = $(shell pwd)

##
## Project
## -------
##

#prepare_project:
#	# Check if APP_NAME folder exists
#	@if [ -d "$(APP_NAME)" ]; then \
#		echo "Folder '$(APP_NAME)' already exists."; \
#	else \
#		mkdir -p $(APP_NAME) && \
#		cd $(APP_NAME) && \
#		echo "Cloning repository from $(REPO_URL)..." && \
#		git clone $(REPO_URL) . && \
#		echo "Changing ownership of '$(APP_NAME)' to $(USER)..." && \
#		chown -R $(USER):$(USER) . && \
#		cd ..; \
#	fi

	# Call the 'start' target after preparation
#	make start_base
#	make start

build: ## Build images
	@$(DOCKER_COMPOSE) pull --parallel --quiet --ignore-pull-failures 2> /dev/null
	$(DOCKER_COMPOSE) build --pull
force_build: ## Build images
	@$(DOCKER_COMPOSE) pull --parallel --quiet --ignore-pull-failures 2> /dev/null
	$(DOCKER_COMPOSE) build --no-cache

start: ## Start containers
	$(DOCKER_COMPOSE) up -d

stop: ## Stop containers
	$(DOCKER_COMPOSE) stop

restart: stop start ## Restart containers

kill: ## Kill and down docker containers
	$(DOCKER_COMPOSE) kill
	$(DOCKER_COMPOSE) down --volumes --remove-orphans

list: ## List current running containers services
	$(DOCKER_COMPOSE) ps

logs: ## Display current running containers logs (Press "Ctrl + c" to exit)
	$(DOCKER_COMPOSE) logs -f

sh: ## Start new bash terminal inside the Symfony Container (for admin : make sh i=admin)
	@echo $(EXEC_PHP) /bin/bash
	-@$(EXEC_PHP) /bin/bash || true

sh_root: ## Start new bash terminal inside the Symfony Container with root user
	@echo $(EXEC_PHP_ROOT) /bin/bash
	-@$(EXEC_PHP_ROOT) /bin/bash || true

init: start sf_install ## Execute "start" tasks and run Symfony install

sf_cc: ## Clean symfony cache & logs files
	if [ -d  "./var/cache" ]; then rm -rf ./var/cache/*; fi;
	if [ -d "./var/logs" ]; then rm -rf ./var/logs/*; fi;

sf_install: ## Composer install vendors (Usage: make sf_install args="-vvv --profile")
	-$(COMPOSER) install $(args)

sf_update: ## Composer update backend vendors (Usage: make sf_update args="-vvv --profile")
	-$(COMPOSER) update $(args) --no-scripts

composer: ## Composer entry command (Usage: make composer args="-v")
	-$(COMPOSER) $(args)

console: ## Symfony console command (Usage: make console args="cache:clear")
	$(SYMFONY) $(args)

.PHONY: build start stop restart kill list logs ssh init sf_cc sf_install sf_update composer console start_consumer

# rules based on files
composer.json:
	$(COMPOSER) update --lock --no-scripts --no-interaction

composer.lock: composer.json
	$(COMPOSER) install --no-scripts --no-interaction

vendor: composer.lock
	$(COMPOSER) install

.DEFAULT_GOAL := help
help:
	@grep -E '(^[a-zA-Z_-]+:.*?##.*$$)|(^##)' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[32m%-15s\033[0m %s\n", $$1, $$2}' | sed -e 's/\[32m##/[33m/'
.PHONY: help

#
.DEFAULT_GOAL := help
help:
	@grep -E '(^[a-zA-Z_-]+:.*?##.*$$)|(^##)' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[32m%-15s\033[0m %s\n", $$1, $$2}' | sed -e 's/\[32m##/[33m/'
.PHONY: help
