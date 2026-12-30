# Our animations

One per exercise of the catalog. About 140 are those of [free-exercise-3d](https://github.com/webmatehq/free-exercise-3d)
(CC0); the rest are drawn with its mannequin and its code, each one with its own movement and equipment. No coach has
checked the technique.

1. Download that repository at commit `f402f9978b16379193d7f80fb55a78035b83ffa3` and run `npm ci` in it.
2. `./prepare.sh FOLDER` puts our files there. The rest is run from that folder, with Chrome, FFmpeg, and `playwright`,
   `pillow` and `numpy` for Python.
3. `python look.py out.png SLUG...` draws the start and the peak of each exercise and says what is wrong: a limb that does
   not reach, a jump, a loop that does not close. `strip.py out.png SLUG 6` draws six moments and `where.py SLUG` says
   which bone jumps.
4. `python render_app.py LIST.txt` makes `app/SLUG.mp4` and `.webp`, which go to `assets/clips/`, with the slug in
   `lib/core/clips.dart`. `twins.py app catalog.json` finds the ones that look alike.

| File | What it has |
| ---- | ----------- |
| `src/kit.js` | `mk(slug, {...})`, what the arms do (`D`) and what they hold (`W`) |
| `src/bases.js` | Postures (`B`) and leg movements (`L`) |
| `src/muscles.js` | The muscles that each exercise paints, taken from the catalog |
| `src/our_*.js` | The exercises, one line each |
