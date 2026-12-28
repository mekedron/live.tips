/**
 * The parts of three.js that the scenes in their own files use. The first file carries
 * them once and hands them over, see kit.js. The build stops when a scene uses
 * something that is missing here.
 */
export {
  AdditiveBlending, BackSide, BoxGeometry, BufferGeometry, CircleGeometry, Color,
  CylinderGeometry, DoubleSide, Float32BufferAttribute, Group, Mesh, MeshBasicMaterial,
  MeshStandardMaterial, PlaneGeometry, RepeatWrapping, SphereGeometry, SRGBColorSpace,
  TextureLoader, Vector3,
} from '../../vendor/three.module.min.js';
