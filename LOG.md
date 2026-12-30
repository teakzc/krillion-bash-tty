# About

This is a casual chronological log of my development of this script

# Log

Krillion.io has api which I can use.

For example:

https://krillion.io/api/today

```
{
  "date": "2026-12-28",
  "revision": "266abd5211e176c20dfdb7592ff31322a1638f52.3367398fdc87bb3a0b5da3410b603ccc3b58cedc996d2de473e5c9d52e17c5ca",
  "dayNumber": 166,
  "resetsAt": "2026-12-29T05:00:00.000Z",
  "prompts": [
    {
      "id": "p1",
      "text": "Name a country where bears live in the wild"
    },
    {
      "id": "p2",
      "text": "Name something with physical numbered buttons"
    },
    {
      "id": "p3",
      "text": "Name a movie set outside the US but still on our planet (1,000+ IMDb votes)"
    },
    {
      "id": "p4",
      "text": "Name a job that only exists because of computers or the internet"
    },
    {
      "id": "p5",
      "text": "Name a desert or mountain range"
    },
    {
      "id": "p6",
      "text": "Name a music artist born in 2000 or later with over 500K monthly listeners on Spotify"
    },
    {
      "id": "p7",
      "text": "Name something designed to be mounted on a wall or ceiling"
    }
  ]
}
```

I can use curl to get the API.

To update on this, I used jq to parse it and turn into array.

I also want it to look nice so I will use gum.

# I forgot to update this, so i will delete this, just leaving this here