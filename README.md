# HazVsRPG Collectible Tracker

A tiny, zero-install tool for tracking **100% collection progress** in a video game live on stream. It adds up the numbers in a bunch of text files and writes your progress to two files that OBS can display:

| File | Example | What it shows |
|------|---------|---------------|
| `total.txt` | `147 / 19022` | Running total out of your goal |
| `percentage.txt` | `0.77%` | That total as a percentage |

You keep pressing your **Stream Deck** buttons like normal. Every time a number changes, these two files update automatically.

> Built for Windows. No installation needed — it runs on PowerShell, which is already on every Windows PC.

---

## How it works

```
source-text-files/        <- one .txt per collectible type (each holds a number)
  helmets.txt
  rings.txt
  weapons.txt
  ...

target.txt                <- your 100% goal (the "X")
        |
        v
  START-MONITOR.bat       <- run this; it watches the files and tallies them
        |
        v
total.txt                 <- 147 / 19022     } point OBS text sources
percentage.txt            <- 0.77%           } at these two files
```

The tracker sums **every** `.txt` file in `source-text-files/`, so you can add as many categories as you want.

---

## Setup

### 1. Put the folder somewhere it can stay
Copy the whole `calculate-percentage` folder to your PC. Keep all the files together — don't separate them. It can live anywhere (Desktop is fine).

### 2. Add one text file per collectible type
Open the `source-text-files` folder and make **one `.txt` file for each category** you're tracking, for example:

```
helmets.txt
chest-armor.txt
gauntlets.txt
leggings.txt
rings.txt
weapons.txt
shields.txt
```

Each file should just contain a single number — start with whatever you've already collected. The file **names don't matter** to the program; it adds up every `.txt` in the folder. When you find a new helmet, your Stream Deck button bumps `helmets.txt` up by 1 and the tracker counts it.

> Tip: right-click inside the folder → **New → Text Document** to make one.

### 3. Set your goal (the X number)
Open `target.txt` and put in the total number of items needed for 100% completion — the number everything is counted out of. Save the file. That's the `/ X` part of the total.

### 4. Start the tracker
Double-click **`START-MONITOR.bat`**.

A black window opens and stays open — that means it's working. Leave it open the whole time you're playing/streaming. Closing the window stops the tracker.

> **First run:** Windows might show a blue *"Windows protected your PC"* box. Click **More info → Run anyway**. This only happens once.

### 5. Show it on stream (OBS)
In OBS, add a **Text** source:

- Check **Read from file**
- Browse to `total.txt` (shows `147 / 19022`)

Add a second Text source the same way for `percentage.txt` (shows `0.77%`).

Now whenever a Stream Deck button changes a count, the numbers on stream update on their own.

---

## Good to know

- **Add or remove** category files anytime in `source-text-files/` — no config to change.
- **Change the goal** anytime by editing `target.txt`.
- **Made a mistake?** Just edit any category `.txt` to the right number and save — it recalculates instantly.
- **Curious how it works?** It's all in `monitor.ps1` — open it in Notepad to read the source.
