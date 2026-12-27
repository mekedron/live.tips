/**
 * Scene registry — the backdrop sets the vessel can stand in.
 *
 * A scene is a plain object:
 *   key/label      — identity for the picker, ?scene= URL param and the API
 *   dome           — 4 gradient stops (floor→zenith) for the PMREM reflection
 *                    dome; re-baked on scene switch so coin/glass reflections
 *                    match the set (amber in the pub, moonlit blue outside)
 *   hemi           — [skyColor, groundColor, intensity] hemisphere light
 *   keyL, rimL     — [color, intensity] for the camera-following key/rim rig
 *   bg             — background: [3 gradient stops], 'theme', or a
 *                    (ctx2d) => {} painter over a 512×512 canvas
 *   glassEnv       — vessel-glass envMapIntensity multiplier (warm domes
 *                    reflect across the whole glass and read as frosting)
 *   orbit          — how far the camera may turn to each side, in radians
 *
 * Optional:
 *   needs          — model keys (models.js) that must be unpacked before build
 *   themed         — its colours follow the theme: it is built again on a change
 *   bar            — its table is a long counter: glasses of beer are pushed along it
 *   coinEnv        — how strongly coins reflect the dome (1)
 *   exposure       — brightness of the lit things (1.06)
 *   bloom          — { threshold, strength } of the glow (0.68, 0.45)
 *   glow           — tint of the warm light behind a full vessel
 *   glassEdge      — colour of a thin outline on clear glass
 *
 *   build(gr, spec, theme) — add meshes to the THREE.Group `gr`. The vessel sits at
 *                    the origin with its base at y = 0; put the support's top
 *                    surface at y ≈ -0.02. The set scales with `spec.k`, so that the
 *                    picture is the same for every vessel, and its table is wide
 *                    enough for the full ones at the sides. Everything in
 *                    the group is auto-disposed on scene switch — geometries,
 *                    materials, canvas maps, instance buffers. May return an
 *                    object that travels with the camera (a far picture).
 *
 *   gr.userData.whole — meshes that must not be cut at the lower edge: whole or hidden.
 *                    With userData.least they get smaller first, hanging from their origin.
 *   gr.userData.wide — meshes at the sides, hidden when the screen is too narrow for them
 *
 * Adding a scene = drop a file here, import it below, add it to the array.
 * A set from a model: write a script in renderer/models-src, list the file in
 * models.js and renderer/ASSETS.md, name it in `needs` and add its parts in
 * build() (see metro.js).
 */
import abstract from './abstract.js';
import pub from './pub.js';
import concert from './concert.js';
import street from './street.js';
import metro from './metro.js';
import cafe from './cafe.js';
import fair from './fair.js';

export const SCENES = [abstract, pub, concert, street, metro, cafe, fair];
