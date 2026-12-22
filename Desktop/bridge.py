"""Läser endast FORGE2-poster från klientens General.log."""
import json
import re
import time

RECORD = re.compile(rb"(?:^|\s|\])FORGE2 (\d{10}) (\d{1,9}) (\d{1,3})/(\d{1,3}) ([a-f0-9]{2,720})\s*$")
LIMIT = 8 << 20


class Reader:
    def __init__(self):
        self.offset = 0
        self.anchor = self.tail = b""
        self.key = None
        self.packet = None

    def line(self, line):
        if b"FORGE2 " not in line:
            return
        match = RECORD.search(line)
        if not match:
            return
        stamp, seq, part, total = map(int, match.groups()[:4])
        if not 1 <= part <= total <= 256 or stamp > time.time() + 60:
            return
        key = (stamp, seq, total)
        if part == 1:
            self.key, self.next, self.data = key, 1, bytearray()
        if self.key != key or part != self.next:
            return
        try:
            self.data.extend(bytes.fromhex(match[5].decode()))
            self.next += 1
            if part != total:
                return
            x = json.loads(self.data.decode("utf-8"))
            if not isinstance(x, dict) or not isinstance(x.get("name"), str) or not x["name"]:
                return
            if any(type(x.get(k)) is not int or x[k] < 0 for k in ("money", "level")) or not x["level"]:
                return
            for field in ("skills", "bags", "gear"):
                if x.get(field) is not None and (not isinstance(x[field], list) or
                        not all(isinstance(row, dict) for row in x[field])):
                    return
            x.update(stamp=stamp, seq=seq)
            json.dumps(x, allow_nan=False)
            self.packet = x
        except (ValueError, RecursionError):
            self.key = None

    def poll(self, path):
        with path.open("rb") as f:
            size = f.seek(0, 2)
            f.seek(self.offset - len(self.anchor))
            if size < self.offset or f.read(len(self.anchor)) != self.anchor:
                self.__init__()
            if not self.offset:
                self.offset = max(0, size - LIMIT)
            f.seek(self.offset)
            data = f.read(LIMIT).rstrip(b"\0")
        self.offset += len(data)
        self.anchor = (self.anchor + data)[-128:]
        lines = (self.tail + data).split(b"\n")
        self.tail = lines.pop()
        if len(self.tail) > 8192:
            self.tail = b""
        for line in lines:
            self.line(line)
        return self.packet


def watch(path, state, cache=None):
    reader = Reader()
    last = None
    if cache:
        try:
            saved=json.loads(cache.read_text("utf-8"))
            if isinstance(saved,dict) and type(saved.get("stamp")) is int and saved["stamp"]<=time.time()+60 and saved.get("name"):
                last=saved
        except (ValueError,OSError):
            pass
    while True:
        try:
            fresh=reader.poll(path)
            if fresh and fresh is not last and (not last or fresh["stamp"]>=last["stamp"]):
                last=fresh
                if cache:
                    tmp=cache.with_suffix(".tmp")
                    tmp.write_text(json.dumps(last),encoding="utf-8")
                    tmp.replace(cache)
        except OSError:
            pass
        state.update(character=last,log="Waiting for /fg sync auto" if not last else "Snapshot received")
        time.sleep(1)
