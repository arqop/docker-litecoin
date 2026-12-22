# ARQOP Litecoin Core

Litecoin Core `v0.21.5.8`, pinned to upstream commit `ec1b6489a900d09cf5991e220dce089c77a232a2`, built from the ARQOP fork. The image includes wallet support and runs an unpruned node with `txindex=0`; Miningcore needs current block templates and block submission, not a transaction index.

`compose.yaml` publishes P2P port 9333 and exposes authenticated RPC only on the private `10.240.70.0/24` Docker network. RPC credentials are supplied through `.env` and mounted as Docker secrets. The persistent chain directory is `litecoin-data/`.

The root ARQOP Compose includes this service. Build locally with `make build`; start it with `make up`. First sync downloads the full Litecoin chain and may take substantial time.
