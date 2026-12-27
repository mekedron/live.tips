/**
 * What the first file lends to a scene file, so that no scene brings its own copy.
 * build.mjs turns the imports of these four modules in a scene into reads from here.
 */
import * as three from './three.js';
import * as lib from './lib.js';
import * as models from '../models.js';
import * as ui from '../../shared/ui.js';

export const kit = { three, lib, models, ui };
