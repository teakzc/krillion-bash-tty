#! /usr/bin/env bash

echo ===========================
echo Welcome to krillion.io-tty!
echo Beginning descent!
echo ===========================

response=$(curl -fsS "https://krillion.io/api/today")
mapfile -t prompts < <(jq -r '.prompts[].text' <<< $response)

for prompt in "${prompts[@]}"; do
    echo $prompt
    read -p "Please input answer: " answer
    echo $answer
done