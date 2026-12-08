# Changelog

Notable changes to kvoice, for people who use it. Versions follow
[Semantic Versioning](https://semver.org). The first release is 0.1.0.

Each release has a `## X.Y.Z — YYYY-MM-DD` section, written before the
release is tagged; the release notes on GitHub are that section. A tag
without one is refused.

## Unreleased

## 0.2.1 — 2026-12-08

- New option for the Cohere Transcribe models: **Remove filler words**, in
  Speech Models under the model in use. When it is on, the model itself
  leaves out English filler words such as “um” and “uh” (Chinese fillers
  such as 嗯 are kept for now). It is off by default, so the transcript
  keeps every word you said. The switch appears only while a Cohere
  model is in use, and it applies from your next dictation.
- Cohere Transcribe 2.0 Nano can now run on the GPU + CPU setting in
  Speech Models › Runtime details. It gives the same text there as on the
  Neural Engine but uses more memory, so the Neural Engine stays the
  recommended choice.

## 0.2.0 — 2026-12-08

- Two new speech models in Speech Models: **Cohere Transcribe 2.0 Nano**
  (about 530 MB) and **Cohere Transcribe 2.0** (about 4.3 GB, the most
  accurate; it needs several gigabytes of memory while loaded, so it suits
  Macs with memory to spare).
  Both run on your Mac, understand 14 languages including Chinese,
  English and Japanese, add punctuation, and can detect the language
  themselves. They transcribe after you finish speaking, with no live
  preview, and the dictionary does not apply to them.
- Fixed: checking a downloaded speech model before loading it used as much
  memory as the model file itself (several gigabytes for the larger models);
  it now uses a few megabytes.
- Choosing a language in Settings, instead of Auto, is recommended for long
  Chinese or Japanese dictation with the Cohere models.
- **After updating, download Parakeet, Nemotron, SenseVoice, Paraformer and
  the end-of-utterance model again.** The speech library they run on was
  updated, so an installed copy no longer matches what this version
  trusts: Speech Models marks it as corrupt and dictation waits until you
  download it again. Whisper
  and Apple Speech are not affected.

## 0.1.9 — 2026-10-22

- A new app icon: the menu-bar mark — orange level bars and a white
  microphone — on the dark tile, so the Dock, Finder and the menu bar show
  the same sign.
- Fixed: with a muted microphone or an input that delivers only silence,
  the recorder stayed on "Starting mic…" for as long as you held the key.
  It now starts recording after about two and a half seconds of silence;
  Bluetooth headsets still wait for their microphone to come up.
- Fixed: the small recorder cut off "Starting mic…" and the AI action's
  name ("Clean… ⌘1"). Both now read in full; when space is short the ⌘
  number is left out first.
- Fixed: with AI off, the recorder showed the default action struck
  through, which looked like that action was running. It now says "AI off",
  like the menu-bar panel and Home.
- Fixed: relaunching after changing the interface language (or Help ›
  Restart) left the old copy running for about seven seconds, during which
  the shortcut was not ready.
- The built-in AI actions (Clean Up, Polish, Translate and the others)
  and their descriptions now appear in Chinese when the interface is in
  Chinese. Actions you renamed keep the name you gave them.

## 0.1.8 — 2026-10-22

- Fixed: Interface language, and the other drop-downs on settings cards
  (Sound, Maximum recording length, Keep audio for, Delete transcripts
  older than, Custom input device), showed their choices greyed out and
  could not be changed.
- Fixed: while a speech model was getting ready, the menu bar said it was
  downloading even after the download had finished. The menu bar, Home and
  Speech Models now all say the same step: downloading, verifying,
  installing, loading, or optimizing for your Mac the first time.
- Fixed: the progress bar in the menu-bar panel stood still while a model
  loaded. It now moves while the time is unknown (it holds still with
  Reduce Motion on) and fills when the download size is known.

## 0.1.7 — 2026-10-22

A new look for the whole app, in light and dark.

- The recorder is redrawn: an orange mic while you speak, the AI action
  that will run (switch it with ⌘1–⌘0 while recording), live level bars,
  a timer and the words as they are heard.
- The menu bar icon opens a new status panel: what KVoice is doing, the
  last dictation, and the AI action to use, all in one place. Picking an
  action there also turns AI Actions on. Right-click the icon for the full
  menu.
- The settings window has a new sidebar and a Home page with your
  readiness, recent dictations and a short test.
- Every settings page moved onto clear cards. Status always reads as a
  coloured dot with words, never colour alone.
- AI Actions is reorganised: an on/off switch with one line of status
  (which action, where it runs), then where AI runs, then your actions.
  Click an action to make it the default; double-click it (or Edit…) to
  change its name, prompt, trigger words and shortcut in one sheet.
- When you set up an OpenAI-compatible provider, Fetch Models asks it
  which models it serves; filter the list and click one to use it. The
  recommended models are updated to each provider's current ones (for
  example GPT-6 Luna, Gemini 3.5 Flash-Lite, Claude Haiku 5.5).
- History has a stats strip, a "With AI" filter, and shows which model
  transcribed each entry.
- Dictionary terms are chips you can edit in place; select several to
  remove them together.
- Speech Models can be filtered by language and by live text.
- The setup wizard is redrawn, with the same steps.
- Fixed: VoiceOver now reads the menu bar icon, the selected choice on
  every card, chip and row, and the History page without hanging.
- Fixed: while a model downloads, the menu bar icon still shows a warning
  when a dictation is blocked.

## 0.1.6

- The built-in AI Actions now follow you when you correct yourself: say
  "let's do two — no, wait, three" and the result says three.
- Clean Up now also drops the Chinese filler "那个", and Translate and
  Translate 2 drop fillers such as "um" and "嗯" before translating.
- Translate and Translate 2 clean up the speech before translating it, so a
  self-correction or a filler no longer shows up in the translation, and
  the reply is the translation alone.
- TODO List keeps every task you dictate, including changes to a plan such
  as moving a meeting.
- The writing actions (Prompt, Message, Notes, Writing, Email Draft,
  Summarize, TODO List) now consistently keep the language you spoke unless
  you ask for another one.
- If you never edited a built-in action, it picks up the new instructions
  on its own. Actions you edited are left exactly as they are.
- A safeguard for Right Option and the other lone modifier keys as the
  recording key: if KVoice misses the key's release, the next press still
  works, and KVoice checks on its own whether the key is still held. This
  was seen with simulated key presses; we have not reproduced it on a
  physical keyboard.
- With AI Actions on and the Default Action set to "None", KVoice no longer
  runs an AI step on your dictation. As the settings say, nothing runs
  until you choose an action. With action triggers on, starting a sentence
  with an action's trigger word still runs that action.
- The "KVoice Shortcut" window is now shown in Simplified Chinese when the
  interface is in Chinese.

## 0.1.5

- KVoice can now be installed and updated with Homebrew:
  `brew install --cask kccarlos/tap/kvoice`. It is the same notarized build
  as the DMG.

## 0.1.3

- New app icon and menu-bar icon.
- On a Mac with macOS 26 or later, a new setup now starts with Apple Speech
  when it supports your language: it is ready in seconds, with nothing large
  to download. Whisper is one click away in the setup window, which says what
  it downloads and that its first load takes a few minutes.
- The first time a model such as Whisper loads on your Mac, kvoice now says
  "Optimizing for your Mac — first time only" in the setup window, Speech
  Models, the menu bar and the recorder, instead of a plain "Loading" that
  looked stuck. Later loads take seconds and say so.
- Fixed: clicking another model action while a model was loading could throw
  away minutes of first-time optimization and start it over. The load now
  always finishes; an action that has to wait says why instead of doing
  nothing.

## 0.1.2

The first build accepted for the Mac App Store; the app is otherwise the same
as 0.1.1.

- The Mac App Store package now carries everything App Store Connect checks
  for (verified with Apple's validation before release).

## 0.1.1

The first Mac App Store build, and the same app as 0.1.0 for everyone else.

- The Mac App Store edition is now packaged correctly for upload.
- More reliable automated tests on slower build machines; no change to how
  the app behaves.

## 0.1.0

The first public version. It includes:

- Push-to-talk, toggle and hybrid dictation from a global shortcut, with a
  recorder that never takes focus from your app.
- On-device transcription with Whisper large-v3-turbo, plus Parakeet,
  Nemotron, SenseVoice and Paraformer models, and Apple Speech on macOS 26 or
  later.
- Text inserted directly into the focused app through Accessibility, with
  typed keystrokes as a fallback and the clipboard only when there is nowhere
  to insert.
- A Dictionary for names and jargon.
- Optional AI Actions (thirteen built in, editable, plus your own) through
  any OpenAI-compatible endpoint or Apple Intelligence on this Mac.
- Optional History with search, retention settings, re-transcription,
  audio-file transcription and exports.
- Shortcuts, Siri and Spotlight actions.
- English and Simplified Chinese interface.
- Two editions: a notarized direct download and a sandboxed Mac App Store
  version.
