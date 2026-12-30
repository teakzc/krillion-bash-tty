#! /usr/bin/env bash

gum style \
	--foreground 212 --border-foreground 212 --border double \
	--align center --width 50 --margin "1 2" --padding "1 4" \
	'Welcome to krillion.io tty!'

cache="today.json"

if ! jq -e '(.resetsAt | sub("\\.[0-9]+Z$"; "Z") | fromdate) > now' "$cache" >/dev/null 2>&1; then
    curl -fsS "https://krillion.io/api/today" -o "$cache.tmp" && mv "$cache.tmp" "$cache" || exit 1
fi

daily=$(cat "$cache")
mapfile -t prompts < <(jq -r '.prompts[].text' <<< $daily)
mapfile -t ids < <(jq -r '.prompts[].id' <<< "$daily")

revision=$(jq -r '.revision' <<< "$daily")
date=$(jq -r '.date' <<< $daily)

if [[ ! -s player_id ]]; then
    cat /proc/sys/kernel/random/uuid > player_id
fi
playerId=$(cat player_id)
runId=$(cat /proc/sys/kernel/random/uuid)

points=0

for i in "${!prompts[@]}"; do

    # add live timer for 30 sec later

    gum style \
        "${prompts[$i]}"

    answer=$(gum input --placeholder "Enter your answer")

    body=$(
        jq -n \
        --arg date "$date" \
        --arg revision "$revision" \
        --arg promptId "${ids[$i]}" \
        --arg answer "$answer" \
        --arg playerId "$playerId" \
        --arg runId "$runId" \
        '{$date, $revision, $promptId, $answer, previewCorrection: true, $playerId, $runId}'
    )

    response=$(
        curl -fsS \
        -H "Content-Type: application/json" \
        -d "$body" \
        "https://krillion.io/api/submit"
    )

    accepted=$(jq -r '.accepted' <<< $response)

    if $accepted;
        tier=$(jq -r '.tier' <<< $response)
        score=$(jq -r '.score' <<< $response)

        gum style \
        "$tier +$score PTS"
    fi
done