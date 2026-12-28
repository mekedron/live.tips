# Model scripts

Each script builds its model from nothing and writes the finished file. Made
with **Blender 5.3.1**, run without a window from this folder:

```sh
B="blender -b --factory-startup --python"
M=../src/stage3d/models
$B hat.py   -- $M/hat.glb
$B bag.py   -- $M/bag.glb
$B tin.py   -- set $M/tin.glb
$B bucket.py -- set $M/bucket.glb
$B chest.py -- set $M/chest.glb
$B cauldron.py -- set $M/cauldron.glb
$B guitar-case.py -- set $M/guitar-case.glb
$B fair.py  -- set $M/fair.glb
$B fair.py  -- sky $M/fair-sky.jpg
$B fair.py  -- sky $M/fair-evening-sky.jpg evening
$B metro.py -- set $M/metro.glb
$B pub.py   -- set $M/pub.glb
$B street.py -- set $M/street.glb
$B concert.py -- set $M/concert.glb
$B cafe.py -- set $M/cafe.glb
$B tavern.py -- set $M/tavern.glb
```

`fair.py`, `metro.py`, `pub.py`, `street.py`, `concert.py`, `cafe.py` and `tavern.py` also draw a quick preview: `-- look preview.png`, and
`-- look preview.png phone` for a tall one. Then run `npm run build`, look at the
result in `dev.html`, and add new files to `../ASSETS.md`.

- **Coordinates** are the stage's: x right, y up, z towards the audience. The
  vessel stands on the origin. Size 1 is the hat; the stage scales a set so that
  every vessel gets the same picture.
- **Light in a set is baked** into the corners of its faces, so the stage needs no
  lamps and no shadows for it. A corner that is hidden inside another part bakes
  black: keep corners in the open, and use enough of them where a shadow falls.
- **Two lights for one model:** `fair.py` bakes the day and the evening into the same corners,
  as `COLOR_0` and `COLOR_1`. The stage stores the shape once and each light in the file of its scene.
- **A vessel or a bag** gets only soft contact shade, because the scene lights it.
- **`detail('tufts', 'dot')`** names the small things that the quality "Low" leaves out. Pick only
  what nobody misses, and nothing whose baked shadow would stay behind as a stain.
- **Behind the vessel it stays dark and calm.** Only the money is gold.
