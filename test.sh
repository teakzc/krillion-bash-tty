#! /usr/bin/env bash

gum style  \
	--foreground 212 --border-foreground 212 --border double \
	--align center --width 50 --margin "1 2" --padding "1 4" \
	'Welcome to krillion.io tty!'

cache="today.json"

if ! jq -e '(.resetsAt | sub("\\.[0-9]+Z$"; "Z") | fromdate) > now' "$cache" >/dev/null 2>&1; then
    curl -fsS "https://krillion.io/api/today" -o "$cache.tmp" && mv "$cache.tmp" "$cache" || exit 1
fi

daily=$(cat "$cache")
mapfile -t prompts < <(jq -r '.prompts[].text' <<< $daily)

date=$(jq -r '.date' <<< $daily)

echo $date

for prompt in "${prompts[@]}"; do
    echo $prompt
    answer=$(gum input --placeholder "Enter your answer")
    body=$(jq -n --arg answer "$answer" '{answer: $answer}')
    # response=$(
    #     curl -sS -i \
    #     -H "Content-Type: application/json" \
    #     -d "$body" \
    #     "https://krillion.io/api/submit"
    # )
done