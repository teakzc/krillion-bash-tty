#! /usr/bin/env bash

tier_style() {
    case $1 in
        plankton)  color="#8fa3c4" label="🫧 PLANKTON" ;;
        tooclever) color="#ff9f43" label="🪝 TOO CLEVER" ;;
        schooler)  color="#4de3ff" label="🐟 SCHOOLER" ;;
        rare)      color="#ff5252" label="🦑 RARE" ;;
        deepcut)   color="#9d7bff" label="🦈 DEEP CUT" ;;
        krillion)  color="#ffd166" label="🌟 ONE IN A KRILLION" ;;
        *)         color="#e8f1ff" label="$1" ;;
    esac
}

display_timeout() {
    gum join \
        "$(gum style --margin "0 0 0 2" --padding "0 3" --border rounded \
            --border-foreground 196 --foreground 196 --bold "TIME'S UP")" \
        "$(gum style --padding "0 3" --border rounded \
            --border-foreground 240 --foreground 240 "+0 PTS")"
}

display_result() {
    local -x CLICOLOR_FORCE=1

    tier_style $tier

    gum join \
    "$(gum style --margin "0 0 0 2" --padding "0 3" --border rounded \
        --border-foreground "$color" --foreground "$color" --bold "${tier^^}")" \
    "$(gum style --padding "0 3" --border rounded \
        --border-foreground 220 --foreground 220 "+$score PTS")" \
    "$(gum style --padding "0 3" --border rounded \
        --border-foreground 240 --foreground 240 "$((points * 10)) DEPTH")"
}

ask_question() {
    local enough_time=$((timeleft - SECONDS))

    if ((enough_time <= 0)); then
        return 3
    fi

    local answer
    answer=$(gum input --timeout "${enough_time}s" --header "${enough_time}s left" \
        --value "$correction" --placeholder "Enter your answer")

    if (( $? == 124 )); then
        return 3
    fi

    local body=$(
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
    ) || return 1 # return no if this doesnt work

    correction=$(jq -r '.correction // empty' <<< "$response")

    jq -e '.accepted' <<< "$response" >/dev/null
}

gum style \
	--foreground 212 --border-foreground 212 --border double \
	--align center --width 50 --margin "1 2" --padding "1 4" \
	'krillion.io-tty' \
    'the daily dive'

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
    gum style \
        "${prompts[$i]}"

    correction=""
    timeleft=$((SECONDS + 25))

    while true; do
        ask_question
        status=$?

        if ((status == 0)); then
            tier=$(jq -r '.tier' <<< $response)
            score=$(jq -r '.score' <<< $response)
            points=$((points + $score))

            display_result

            break
        elif ((status == 3)); then
            display_timeout
            break
        fi
    done
done

gum style --margin "0 0 0 2" --padding "0 3" \
    --foreground 212 --border-foreground 212 --border double \
	--align center --width 50 --margin "1 2" --padding "1 4" \
    "Final Score:" \
    "$points"