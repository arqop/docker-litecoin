#!/bin/sh
set -eu
umask 077

rpc_user=$(cat /run/secrets/rpc_user)
rpc_password=$(cat /run/secrets/rpc_password)
install -d -m 0700 /run/litecoin /var/lib/litecoin
cat > /run/litecoin/litecoin.conf <<CONFIG
server=1
daemon=0
printtoconsole=1
listen=1
port=9333
rpcport=9332
rpcbind=10.240.70.2
rpcallowip=10.240.70.0/24
rpcuser=${rpc_user}
rpcpassword=${rpc_password}
CONFIG
unset rpc_user rpc_password
exec /usr/local/bin/litecoind -datadir=/var/lib/litecoin -conf=/run/litecoin/litecoin.conf "$@"
