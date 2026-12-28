/**
 * Vessels whose model has a file of its own, `vessel-<name>.js` beside stage.js, loaded
 * when the vessel is chosen (scenes/files.js). The file brings only the model: sizes,
 * capacity and motion of every vessel are part of stage.js (vessels.js).
 *
 * Adding one = a module here that names its model, a line below, and `standIn` in
 * vessels.js: the vessel that shows until the file is here.
 */
export const VESSEL_FILES = {
  chest: ['vessel-chest'],
  cauldron: ['vessel-cauldron'],
  'guitar-case': ['vessel-guitar-case'],
};
