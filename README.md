# phone-check

Plays my small browser games on a simulated iPhone in the real mobile Safari, on GitHub's own machines. A phone starts sound only after a clean tap, takes it away when another app comes to the front, and has a screen of its own shape: things a desktop browser never shows.

- `plans/*.txt`: what the hand does, one step in each line (`open`, `ready`, `tap`, `drag`, `home`, `front`, `turn`, `shot`, …)
- `hand/`: the hand, a UI test for Xcode
- `probe.html`: goes into the page while it is tested and writes down when sound was asked for, whether it was granted, how loud it is, how many pictures per second, and every error
- `pages/`: builds that are not published yet; everything else comes from the public repositories of the games
- `checks/`: the same games in Chrome and Firefox: errors, pictures per second, loudness; a visitor who clicks, slides and types from the first moment of loading; the phone's rule for sound; a loudspeaker that was taken away. `checks/now.txt` says what runs next
- branches `results` and `results-chrome`: logs and pictures of the last run

The games and this test were made with Claude.
