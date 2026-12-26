<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/icon-dark.png">
    <img src="docs/icon-light.png" width="140" alt="Dhun app icon">
  </picture>
</p>

<h1 align="center">Dhun</h1>
<p align="center"><b>YouTube's taste. Apple Music's sound.</b></p>
<p align="center">An iPhone app that plays YouTube's recommendations through your Apple Music subscription.</p>

## Trailer



https://github.com/user-attachments/assets/8533a43b-79e4-4ced-921e-ae4aedc5de19



## Why I made this

I love how Apple Music sounds, but YouTube has always known what I want to hear next. I was tired of choosing between the two.

I also wanted something for driving and the gym, where I don't want to keep picking songs. In Dhun I choose one, and the rest follows.

*Dhun* (धुन) means "tune" in Hindi.

## What it does

- **Endless radio:** start from any song and get what YouTube would play next, from either YouTube Mix or YouTube Music.
- **Full songs from Apple Music:** nothing is streamed from YouTube.
- **Your own dashboard:** sign in to YouTube to see your YouTube Music home page and moods.
- **Live search:** results appear as you type, and you can paste a YouTube link.
- **Synced lyrics:** they follow the song, show music-only breaks, and let you tap a line to jump to it.
- **Favourites, playlists and saved queues:** playlists are copied to Apple Music, where you can download them.
- **Light and dark mode**, for the app and its icon.

## How it works

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/how-it-works-dark.svg">
  <img src="docs/how-it-works-light.svg" width="100%" alt="You pick a song and Dhun plays it from Apple Music, then asks YouTube what comes next, matches each song and adds it to the queue.">
</picture>

### Matching songs

This is the hard part, because the two services rarely write a song the same way:

| YouTube | Apple Music |
|---|---|
| Lat Lag Gayee \| Race 2 \| Saif Ali Khan, Jacqueline… | Lat Lag Gayee, by Benny Dayal & Shalmali Kholgade |
| Akull - Laal Bindi | Laal Bindi, by Akull |

Dhun cleans up both titles and scores every candidate from 0 to 1:

| Check | Weight |
|---|---|
| Title | 45% |
| Artist, or the film for video titles | 30% |
| Length | 25% |

A song needs 0.75 to be played. Live, remix and cover versions never match the plain one. Songs without a good match are listed in the app instead of being swapped for the wrong one. These are fixed rules, not machine learning, so any mistake can be traced to one check. They live in [`SongMatch.swift`](Dhun/Services/AppleMusic/SongMatch.swift).

### Other problems worth mentioning

- **No paid developer account.** MusicKit needs one, so Dhun uses the older MediaPlayer framework and Apple's public song search.
- **Search limits.** Apple allows about 20 searches a minute. Dhun paces itself, remembers matches, and lets the song you just tapped go first.
- **Uneven playback time.** The music player reports its position irregularly, so the lyric animations count on between readings and ease towards each new one.

## Architecture

SwiftUI, Swift concurrency and no third-party packages.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/architecture-dark.svg">
  <img src="docs/architecture-light.svg" width="100%" alt="Views use stores, stores use protocols, and YouTube, Apple Music and LRCLIB conform to those protocols. AppModel creates everything.">
</picture>

| Folder | What's in it |
|---|---|
| `App` | The entry point, and `AppModel`, the only place that chooses real services |
| `Models` | Plain data, such as songs, lyrics and saved lists |
| `Services` | Everything that talks to YouTube, Apple Music and LRCLIB |
| `Stores` | App state: the player, home, search, library and account |
| `Views` | SwiftUI screens |
| `Support` | Small shared helpers and settings |
| `DhunTests` | Tests for matching, parsing and the player |

Stores depend on small protocols, never on a real service. To add a recommendation source, conform to `Recommending`, add a case to `RadioSource` and list it in `AppModel`. The player doesn't change.

## Run it yourself

You need a Mac with a recent Xcode, an iPhone on iOS 17 or later, and an Apple Music subscription. A free Apple account is enough.

1. Clone the project and open `Dhun.xcodeproj`:
   ```sh
   git clone https://github.com/PGMAC29/Dhun.git
   open Dhun/Dhun.xcodeproj
   ```
2. Under **Targets > Dhun > Signing & Capabilities**, choose your team and change the bundle identifier to your own.
3. Set your name and country in [`Config.swift`](Dhun/Support/Config.swift).
4. Connect your iPhone, choose it at the top of Xcode and press **Run**. Apple Music doesn't play in the simulator.

With a free account the app stops opening after 7 days. Press **Run** again to renew it.

To run the tests, choose a simulator and press **Cmd+U**.

## Limits

- YouTube has no official API for recommendations, so Dhun uses the same private endpoints as its websites. They can change or stop working at any time.
- Filling a new queue takes a few minutes, and the app has to stay open until it's done.
- Only the Music app can download Apple Music songs. Dhun creates the playlist, and you tap download there.
- Apple doesn't share its lyrics with other apps, so some songs won't have any.

## Privacy

Dhun has no server and no tracking. If you sign in to YouTube, the session is kept in your iPhone's Keychain and sent only to YouTube. Searches go to YouTube and Apple, lyrics requests to LRCLIB, and the two source icons load from Google.

## Credits

Made by [**Prakritish Ghosh**](https://github.com/PGMAC29), built together with [Claude](https://claude.ai). Lyrics come from [LRCLIB](https://lrclib.net).

This is a personal, non-commercial project. It isn't connected to or endorsed by Apple, YouTube or Google, and their names belong to them.
