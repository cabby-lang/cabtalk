# Cabtalk

A Latin conversation companion, in Cabpatch's look, written in
[Cabby](https://github.com/cabby-lang/cabby). Talk with it in Latin about
anything — your day, music, books, Rome — and it answers in Latin,
keeping mostly to the words you know, bringing in a few new ones, and
bringing back the ones you've had to ask about. Ancient Greek and Old
English are to come.

By Thomas Paul Whalan.

## What it does

- **Restored classical pronunciation.** The companion writes with long
  marks (ā ē ī ō ū), and its lines are said aloud in restored classical
  Latin (espeak-ng's Latin voice: *c* as k, *v* as w, *ae* as ai, long
  vowels long).
- **Elision, as it's spoken.** A word ending in a vowel, a diphthong or a
  vowel and *m*, before a word beginning with a vowel or *h*, runs on into
  it: *multum ille et terrīs* is said *mult'ill'et terrīs*. The
  companion's Latin is written as it is in classical texts, and the voice
  says it run on, so you get used to hearing it. In the Classroom, a line
  with elisions has them shown under it, smaller, as it's said: what's
  elided faint, with a tie (‿) to the next word. Before *est* and
  *es* it's their *e* that goes (*bonum est*, *bonumst*). Not after an
  interjection (*ō*, *heu*), nor across a full stop or question.
- **Your Latin, put right.** Write (or say) a line in Latin; if it needed
  it, the companion's version of it shows under it, with a sentence on
  why, and it still answers what you meant. Write in English, or ask how
  to say something, and it helps you say it in Latin.
- **Each word explained.** Tap a word of the companion's: its dictionary
  form, its meaning, and its form (*acc. sg. masc.*). The English of each
  line shows under it, or (in ⋯) only when you tap.
- **What you know, kept.** Every word that comes up is kept here
  (`known.tsv`), with how often you've met it, used it and asked about
  it, whoever's answering; the companion's told which you know and which
  to bring back. The conversation's kept too, so it carries on next time.
- **Your voice.** Tap the microphone, say your line in Latin, and tap it
  again: it's sent at once (⋯, **Send what you say at once**, to put it
  in the box instead). With Gemini answering, the recording goes with the
  conversation and Gemini hears it and answers in the same asking, the
  quickest way; what it heard is written in your line. Or whisper.cpp
  hears it on the computer (⋯, **Hearing you**), quickly (its first guess
  at each word, every core), with a model that knows Latin: `base` is
  quick, `small` more careful.

## On a phone

The same app, bigger, for a thumb. To hear the Latin, install **eSpeak
NG** (from F-Droid, or the Play Store): Android's own voices have no
Latin, and eSpeak NG's engine says it in restored classical
pronunciation, as on the computer. Cabtalk uses it by itself once it's
there (⋯ has a link to it until then). What you say into the microphone
is heard by Gemini, with your key.

## Classroom or playground

The switch at the top: **Classroom** is the Latin with all its help (its
English, each word's meaning and form, your Latin put right, what you
know kept); **Playground** is just the Latin, quicker to come: Gemini has
far less to write, it thinks only briefly (⋯ **Playground's model** to
choose another), with no help, for when you want to talk and keep going.
Either way the Latin is written as it is and said aloud with its
elisions; only the Classroom shows them under it.

## Who answers

Tap **⋯**, then **Who answers**:

- **Gemini**, Google's, on its free tier: paste your key in **Gemini's
  key** (it's kept in your keyring, or a file only you can read). Make
  the key in Google AI Studio (aistudio.google.com: Dashboard → Projects,
  import or create one, then API Keys → Create API key). Don't add a
  billing account and it stays free. On the free tier Google may use what
  you send to improve its products, so keep private things out of it.
- **Your own**, a model on your computer or server with
  [Ollama](https://ollama.com): its address (`http://localhost:11434`) and
  the model's name. Free and private; smaller models make more mistakes
  in Latin.

Whichever answers, it's asked the same way and answers in the same form,
so what you know stays here and carries over if you swap.

## Building

Needs Cabby 1.130.0 or newer. To hear its lines: espeak-ng (`espeak-ng`
on Debian and Arch). To speak to it: whisper.cpp, with a model (Cabby's
speech library says how).

```sh
make            # cabtalk
make test       # its tests
sudo make install
make apk        # cabtalk.apk, for Android
```

## Licence

MIT. See [LICENSE](LICENSE).
