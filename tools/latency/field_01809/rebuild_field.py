"""Rebuild Ledger 05 with the three R5 scripts. No imported asset drift."""
import hashlib
from pathlib import Path
import struct
import sys

KEYS = ["scripts/cases/case_" + name + ".gdc" for name in ("game", "journal", "player")]
BASE = "56b5b9e1b6fcd1629335960e50d58fcedb926032c6696234382940a6d77288d5"
TARGET = "33a51dd975cf38823342e0c91fd8596ac9a18e9f22b7434df4943cdd62987461"


def manifest(data):
    assert data[:4] == b"GDPC"
    base, directory = struct.unpack_from("<QQ", data, 24)
    cursor = directory + 4
    entries = {}
    for _ in range(struct.unpack_from("<I", data, directory)[0]):
        length = struct.unpack_from("<I", data, cursor)[0]
        cursor += 4
        name = data[cursor:cursor + length].rstrip(b"\0").decode()
        cursor += length
        offset, size, digest, flags = struct.unpack_from("<QQ16sI", data, cursor)
        content = data[base + offset:base + offset + size]
        assert name not in entries and not flags and len(content) == size
        assert hashlib.md5(content).digest() == digest
        entries[name] = (base + offset, size, cursor - directory, digest)
        cursor += 36
    return base, directory, entries


def splice(left, right, key_name):
    base, directory, records = manifest(left)
    _, _, other = manifest(right)
    assert records.keys() == other.keys() and left[:24] == right[:24]
    assert all(records[key][3] == other[key][3] for key in records if key not in KEYS and key.endswith(".gdc"))
    start, size, cursor, _ = records[key_name]
    new_start, new_size, _, digest = other[key_name]
    replace = right[new_start:new_start + new_size]
    index = bytearray(left[directory:])
    shift = ((new_size - size + 31) // 32) * 32
    assert start >= base and start + size <= directory
    assert 0 <= size + shift - new_size < 32
    result = bytearray(left[:start] + replace + bytes(size + shift - new_size) + left[start + size:directory])
    struct.pack_into("<Q", result, 32, directory + shift)
    struct.pack_into("<Q16s", index, cursor + 8, new_size, digest)
    for position, _, offset, _ in records.values():
        if position > start:
            struct.pack_into("<Q", index, offset, position - base + shift)
    result.extend(index)
    _, _, final = manifest(result)
    assert final.keys() == records.keys()
    for key in final:
        p, n = final[key][:2]
        q, m = (other if key == key_name else records)[key][:2]
        assert result[p:p + n] == (right if key == key_name else left)[q:q + m]
    return bytes(result)


def rebuild(previous, fresh, target):
    if not __debug__:
        raise RuntimeError("Run without -O so digest checks remain enabled")
    left, right = previous.read_bytes(), fresh.read_bytes()
    assert hashlib.sha256(left).hexdigest() == BASE
    for name in KEYS:
        left = splice(left, right, name)
    assert hashlib.sha256(left).hexdigest() == TARGET
    with target.open("xb") as stream:
        stream.write(left)
    print("Verified", TARGET)


if __name__ == "__main__":
    rebuild(*map(Path, sys.argv[1:]))
