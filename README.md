# phone-check

Plays my small browser games on a simulated iPhone in the real mobile Safari, on GitHub's own machines. A phone starts sound only after a clean tap, takes it away when another app comes to the front, and has a screen of its own shape: things a desktop browser never shows.

- `plans/*.txt`: what the hand does, one step in each line (`open`, `ready`, `tap`, `drag`, `home`, `front`, `turn`, `shot`, …)
- `hand/`: the hand, a UI test for Xcode
- `probe.html`: goes into the page while it is tested and writes down when sound was asked for, whether it was granted, how loud it is, how many pictures per second, and every error
- `pages/`: builds that are not published yet; everything else comes from the public repositories of the games
- `checks/`: the same games in Chrome and Firefox: errors, pictures per second, loudness; a visitor who clicks, slides and types from the first moment of loading; the phone's rule for sound; a loudspeaker that was taken away. `checks/now.txt` says what runs next
- `windows/`: the same on Windows in Chrome, Edge and Firefox, and the very first visit on a fresh machine
- names that begin with `x27-` run on macOS 27 with iOS 27.2, everything else on macOS 26 with iOS 26.5
- `pages/stage`: words, two canvases, WebGL and a coloured box. Look at it first when a picture is missing: Safari on GitHub's Macs shows only the box, the simulated iPhones show everything
- branches `results`, `results-chrome` and `results-windows`: logs and pictures of the last run

The games and this test were made with Claude.
