/**
 * The scenes — the backdrop sets the vessel can stand in.
 *
 * One scene is part of the first file, all others have files of their own that are
 * loaded when they are chosen (see files.js). `abstract` is the built-in one: it is the
 * smallest, the app's default, and what shows when a file cannot be loaded.
 *
 * A scene is a plain object:
 *   key/label      — its name in the protocol, and a name to read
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
 *   models         — { key: packed model }, for dressedModel(key) in build()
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
 *   gr.userData.detail — meshes that the quality "Low" leaves out. Small things inside a
 *                    model are named in its script, with detail() of models-src/common.py
 *   gr.userData.wide — meshes at the sides, hidden when the screen is too narrow for them
 *
 * Adding a scene = drop a file here and name it in SCENE_FILES. A set from a model:
 * write a script in renderer/models-src, list the file in renderer/ASSETS.md, import it
 * in the scene, name it in `models` and add its parts in build() (see metro.js).
 */
export { default as BUILT_IN } from './abstract.js';

/** Scene → the files it needs, each one a module in this folder. The last one is the scene. */
export const SCENE_FILES = {
  pub: ['pub'],
  concert: ['concert'],
  street: ['street'],
  metro: ['metro'],
  cafe: ['cafe'],
  tavern: ['tavern'],
  fair: ['fair-set', 'fair'],
  'fair-evening': ['fair-set', 'fair-evening'],
};
