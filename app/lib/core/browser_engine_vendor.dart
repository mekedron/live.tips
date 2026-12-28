/// Whether `navigator.vendor` names Safari's engine. It does in Safari and in
/// every browser that is built on that engine, which on an iPhone or iPad means
/// Chrome and Firefox too. An iPad that reports itself as a Mac has the same
/// vendor. Chrome's own engine says "Google Inc.", Firefox's says nothing.
bool isSafariVendor(String vendor) => vendor.startsWith('Apple');
