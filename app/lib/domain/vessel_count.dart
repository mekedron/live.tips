/// The size of a set's vessel, and what was full when it became that size:
/// [bankedMinor] in [bankedJars] vessels. Every device counts on from here, so
/// all of them count the same, whatever they missed on the way.
///
/// It is stored in `live/current`. An older app changes the size there and
/// nothing else, so the size that the full vessels belong to is stored, too.
class VesselCount {
  const VesselCount(
      {required this.sizeMinor, this.bankedMinor = 0, this.bankedJars = 0});

  final int sizeMinor;
  final int bankedMinor;
  final int bankedJars;

  /// The count of the running set in `live/current`, for [totalMinor] of tips.
  /// Not [recorded]: an older app gave the set its size, and the doc does not
  /// say yet what was full by then.
  static ({VesselCount count, bool recorded}) inDoc(
      Map<String, dynamic> data, int totalMinor) {
    int? read(String field) => (data[field] as num?)?.toInt();
    // A doc without a size is of a very old app, which fills up to the goal.
    final size = read('capacityMinor') ?? read('goalMinor') ?? 0;
    final counted = read(_sizeField);
    if (counted == null) {
      return (count: VesselCount(sizeMinor: size), recorded: false);
    }
    final count = VesselCount(
      sizeMinor: counted,
      bankedMinor: read('bankedMinor') ?? 0,
      bankedJars: read('bankedJars') ?? 0,
    );
    return counted == size
        ? (count: count, recorded: true)
        : (count: count.resized(size, totalMinor), recorded: false);
  }

  static const _sizeField = 'bankedSizeMinor';

  Map<String, int> toDoc() => {
        _sizeField: sizeMinor,
        'bankedMinor': bankedMinor,
        'bankedJars': bankedJars,
      };

  /// How many vessels are full with [totalMinor] of tips.
  int jarsWith(int totalMinor) => resized(sizeMinor, totalMinor).bankedJars;

  /// What is full with [totalMinor] of tips stays full, and the rest goes into
  /// a vessel of the size [newSizeMinor].
  VesselCount resized(int newSizeMinor, int totalMinor) {
    final open = totalMinor - bankedMinor;
    final full = sizeMinor <= 0 || open <= 0 ? 0 : open ~/ sizeMinor;
    return VesselCount(
      sizeMinor: newSizeMinor,
      bankedMinor: bankedMinor + full * sizeMinor,
      bankedJars: bankedJars + full,
    );
  }
}
