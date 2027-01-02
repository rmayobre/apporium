import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'binary.dart';

typedef ZipEntry = ({String name, int method, int compressed, int offset});

/// Where the parts of a ZIP file are.
typedef Zip = ({
  Map<String, ZipEntry> entries,
  int directoryOffset,
  int endOffset,
  Uint8List end,
});

Uint8List readAt(RandomAccessFile file, int offset, int length) {
  if (offset < 0 || length < 0 || offset + length > file.lengthSync()) {
    throw damaged;
  }
  file.setPositionSync(offset);
  final bytes = file.readSync(length);
  if (bytes.length != length) throw damaged;
  return bytes;
}

/// Reads the list of files, without reading the files.
Zip readZip(RandomAccessFile file) {
  final length = file.lengthSync();
  // The end record is 22 bytes, and may be followed by a comment.
  final tailLength = length < 22 + 0xffff ? length : 22 + 0xffff;
  final tail = readAt(file, length - tailLength, tailLength);
  final view = ByteData.sublistView(tail);
  var at = tail.length - 22;
  while (at >= 0 &&
      !(view.getUint32(at, Endian.little) == 0x06054b50 &&
          at + 22 + view.getUint16(at + 20, Endian.little) == tail.length)) {
    at--;
  }
  if (at < 0) throw damaged;

  final end = Uint8List.sublistView(tail, at);
  final record = Reader(end, 10);
  final count = record.u16();
  final directorySize = record.u32();
  final directoryOffset = record.u32();
  final endOffset = length - end.length;
  // Nothing may sit between the list of files and the end record.
  if (directoryOffset + directorySize != endOffset) throw damaged;

  final directory = Reader(readAt(file, directoryOffset, directorySize));
  final entries = <String, ZipEntry>{};
  for (var i = 0; i < count; i++) {
    if (directory.u32() != 0x02014b50) throw damaged;
    directory.take(6);
    final method = directory.u16();
    directory.take(8);
    final compressed = directory.u32();
    directory.take(4);
    final nameLength = directory.u16();
    final extraLength = directory.u16();
    final commentLength = directory.u16();
    directory.take(8);
    final offset = directory.u32();
    final name = utf8.decode(directory.take(nameLength), allowMalformed: true);
    directory.take(extraLength + commentLength);
    // Two files of one name could show Android one and this server another.
    if (entries.containsKey(name)) throw damaged;
    entries[name] = (
      name: name,
      method: method,
      compressed: compressed,
      offset: offset,
    );
  }
  if (!directory.isAtEnd) throw damaged;
  return (
    entries: entries,
    directoryOffset: directoryOffset,
    endOffset: endOffset,
    end: end,
  );
}

/// The content of one file, refused if it is larger than [limit].
Uint8List readEntry(RandomAccessFile file, ZipEntry entry, int limit) {
  final header = Reader(readAt(file, entry.offset, 30));
  if (header.u32() != 0x04034b50) throw damaged;
  header.take(22);
  final skip = header.u16() + header.u16();
  if (entry.compressed > limit) throw damaged;
  final data = readAt(file, entry.offset + 30 + skip, entry.compressed);
  if (entry.method == 0) return data;
  if (entry.method != 8) throw damaged;

  // Unpacked in pieces, so that a file that grows without end is caught early.
  final result = BytesBuilder();
  final filter = RawZLibFilter.inflateFilter(raw: true)
    ..process(data, 0, data.length);
  for (
    var chunk = filter.processed();
    chunk != null;
    chunk = filter.processed()
  ) {
    result.add(chunk);
    if (result.length > limit) throw damaged;
  }
  return result.takeBytes();
}
