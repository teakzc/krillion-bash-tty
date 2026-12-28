#! /usr/bin/env bash

echo Welcome to krillion-tty!

response=$(curl -fsS "https://krillion.io/api/today")
process=$(jq '.prompts' $response)

echo $response
echo $process