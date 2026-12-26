"""Paketering av Nattvarvet med samma Three.js-version som i originalet."""
import base64
import hashlib
import tarfile
import urllib.request

URL = "https://registry.npmjs.org/three/-/three-0.128.0.tgz"
INTEGRITY = "i0ap/E+OaSfzw7bD1TtYnPo3VEplkl70WX5fZqZnfZsE3k3aSFudqrrC9ldFZfYFkn1zwDmBcdGfiIm/hnbyZA=="


def package_game(z, dist, names):
    for name in names:
        z.write("Desktop/Nattvarvet/" + name)
    for name in ("frame.html", "crest.webp", "game.css"):
        z.write("Desktop/FlightFrame/" + name, "Desktop/Nattvarvet/" + name)
    archive = dist / "three-0.128.0.tgz"
    if not archive.is_file():
        urllib.request.urlretrieve(URL, archive)
    if hashlib.sha512(archive.read_bytes()).digest() != base64.b64decode(INTEGRITY):
        raise ValueError("Invalid Three.js archive")
    with tarfile.open(archive, "r:gz") as tgz:
        for src, dest in (("build/three.min.js", "three.min.js"), ("LICENSE", "THREE-LICENSE.txt")):
            with tgz.extractfile("package/" + src) as stream:
                z.writestr("Desktop/Nattvarvet/" + dest, stream.read())
