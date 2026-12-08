class SyllabusFile {
  final String id;
  final String name;
  final int sizeInBytes;

  /// Where the file is on this device.
  final String path;

  const SyllabusFile({
    required this.id,
    required this.name,
    required this.sizeInBytes,
    required this.path,
  });
}
