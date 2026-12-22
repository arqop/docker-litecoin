IMAGE ?= ghcr.io/arqop/docker-litecoin:main

.PHONY: build up logs status
build:
	docker compose build --pull

up:
	docker compose up -d

logs:
	docker compose logs -f --tail=100 litecoin

status:
	docker compose exec litecoin litecoin-cli -datadir=/var/lib/litecoin -conf=/run/litecoin/litecoin.conf -rpcconnect=10.240.70.2 getblockchaininfo
