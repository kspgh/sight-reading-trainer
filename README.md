# Sight Reading Trainer

A MuseScore plugin that writes new practice pieces for sight reading. Choose a voice or instrument and a difficulty, and it opens a fresh score in C major, in 4/4.

Original project: https://musescore.org/en/project/sight-reading-trainer

<img src="sight-reading-trainer-dialog.png" alt="The Sight Reading Trainer dialog set to level 5: Expert for the Bass voice" width="400">

## Requirements

MuseScore Studio 4. It has been tested with 4.7.8 on macOS. MuseScore 3 is not supported by this version.

## Installation

1. Download `sight_reading_trainer.qml` from the [latest release](https://github.com/tomharrisonjr/sight-reading-trainer-2/releases/latest).
2. Copy it into your MuseScore plugins folder:

   | System | Folder |
   |---|---|
   | macOS | `~/Documents/MuseScore4/Plugins` |
   | Windows | `%HOMEPATH%\Documents\MuseScore4\Plugins` |
   | Linux | `~/Documents/MuseScore4/Plugins` |

3. Quit MuseScore if it is running, then open it again.
4. Go to **Home > Plugins**, select **Sight Reading Trainer** and enable it.
5. Run it from the **Plugins** menu.

To update, replace the file, then quit and reopen MuseScore. It keeps using the old copy until you do.

## User guide

### Quick start

1. Open **Plugins > Sight Reading Trainer**.
2. Choose a **Voice / Instrument**.
3. Choose a **Difficulty**.
4. Click **Create Training Sheet** (or press Return).

The piece is saved in `Documents/MuseScore4/Scores` as, for example, `Sight Reading Piano 1.musicxml`, and opened. Each new sheet gets the next number, so earlier ones are not overwritten. Press Esc or click **Exit** to close the dialog without creating a sheet.

### Voice / Instrument

This sets the clef and note range. Ranges are sounding pitches, with middle C written as C4.

| Voice | Range | Clef |
|---|---|---|
| Bass | E2 to E4 | Bass |
| Tenor | C3 to A4 | Treble 8vb |
| Alto | G3 to E5 | Treble |
| Soprano | C4 to A5 | Treble |
| Piano | C4 to G5 | Piano (both clefs) |
| Clarinet | E3 to C6 | Treble |
| Guitar | E2 to E5 | Treble 8vb |

You can pick a different **Clef** afterwards. With **Piano (both clefs)**, the left hand uses the same range one octave lower. The sheet always plays back with a piano sound.

### Difficulty

| Level | BPM / bars | Rhythm | Range | Melody and chords | Piano left hand |
|---|---|---|---|---|---|
| 1: Beginner | 50 / 8 | whole, half, quarter; no rests | C to G | mostly steps; C and G | one whole note per bar |
| 2: Easy | 60 / 8 | adds quarter rests | one octave | steps and 3rds; adds F | one whole note per bar |
| 3: Intermediate | 66 / 16 | adds eighths, dotted quarters, half rests | G below to E above | up to 6ths; adds Am | two half notes per bar |
| 4: Advanced | 72 / 16 | adds eighth rests | full voice range | all leaps; adds Dm | its own melody |
| 5: Expert | 80 / 16 | adds sixteenths and their rests; no whole notes | full voice range | slightly more leaps | its own melody |

On levels 1 to 3 the range starts from the voice's home C (C3 for Bass, Tenor and Guitar, C4 for the others) and stays within the voice's range.

Changing the voice, BPM, number of bars or count-in keeps your level. Changing note values, rests, range or **Only Cmaj** switches to **Custom**.

### Other settings

| Setting | What it does |
|---|---|
| **BPM** | Tempo written on the score. |
| **Num Measures** | Number of bars, not counting the count-in. Multiples of 8 give complete phrases. |
| **Show settings on score** | Prints the settings at the top of the page, so you can set up the same kind of sheet again. |
| **Add count in measure** | Adds an empty bar at the start. |
| **Notes** / **Rests** | Which note and rest lengths may appear. |
| **Max Rests per Measure** | Upper limit on rests in each bar. |
| **Only Cmaj** | Keeps to C major and builds structured music (see below). |
| **Max Note** / **Min Note** | Range as MIDI numbers: 60 is middle C. Min Note is the lowest note; Max Note is one more than the highest (73 allows up to C5). |

Your settings are remembered for next time.

### How the music is built

With **Only Cmaj** ticked:

- Music comes in 4-bar phrases, in question and answer pairs. The answer starts like the question and ends on C.
- Each bar follows a chord from a common progression, with chord notes mostly on beats 1 and 3.
- Small intervals are more common than large leaps.
- Rhythms are built from patterns that line up with the beat.
- Some lengths depend on others: dotted quarters need both quarter and eighth notes, and eighth and sixteenth rests need the matching notes ticked.

With **Only Cmaj** unticked, sharps are included and notes and rests are chosen more freely, without phrases or chords.

### Troubleshooting

- **The plugin is not in the menu:** check that the file is in the plugins folder and enabled under **Home > Plugins**.
- **Changes to the plugin have no effect:** quit MuseScore completely and reopen it.
- **"Could not write" message:** check that `Documents/MuseScore4/Scores` exists in your home folder. The plugin always saves there.

## Credits

- [Karsten Spriestersbach](https://github.com/kspgh) wrote the [original plugin](https://github.com/kspgh/sight-reading-trainer).
- jeetee helped the original with tempo changes.
- [Mitch Curtis](https://github.com/mitchcurtis) made the [first fixes for MuseScore 4](https://github.com/kspgh/sight-reading-trainer/pull/2).
- Tom Harrison developed version 2.0.0.

## License

See [LICENSE](LICENSE).
