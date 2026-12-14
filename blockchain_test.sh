#!/bin/bash

# UrbanMove Taxi Services - Blockchain Testing

RPC_URL="http://127.0.0.1:7545"
CONTRACT="0xe78A0F7E598Cc8b0Bb87894B0F60dD2a88d6a8Ab"

echo "UrbanMove Taxi Services"
echo "Blockchain Network Testing"
echo "--------------------------------"

echo "1. Check blockchain connection"

curl -s -X POST "$RPC_URL" \
-H "Content-Type: application/json" \
-d '{"jsonrpc":"2.0","method":"eth_chainId","params":[],"id":1}'

echo ""
echo "--------------------------------"

echo "2. Check current block number"

curl -s -X POST "$RPC_URL" \
-H "Content-Type: application/json" \
-d '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":2}'

echo ""
echo "--------------------------------"

echo "3. Check smart contract balance"

curl -s -X POST "$RPC_URL" \
-H "Content-Type: application/json" \
-d "{\"jsonrpc\":\"2.0\",\"method\":\"eth_getBalance\",\"params\":[\"$CONTRACT\",\"latest\"],\"id\":3}"

echo ""
echo "--------------------------------"
echo "Blockchain requests completed."