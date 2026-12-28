#! /usr/bin/env bash

echo Welcome to krillion-tty!

response=$(curl -fsS "https://krillion.io/api/today")
mapfile -t prompts < <(jq -r '.prompts[].text' <<< $response)

echo ${prompts[0]}