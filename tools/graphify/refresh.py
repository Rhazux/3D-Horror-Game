"""Refresh the shared Graphify graph from the staged Odložené spisy project."""
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import posixpath
import re
import shutil
import subprocess
import tempfile
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parents[2]
OUTPUT = ROOT / "graphify-out" / "graph.json"
NATIVE = {".py", ".ps1", ".md", ".js", ".ts", ".sh", ".json", ".yml", ".yaml"}
GODOT = {".gd", ".tscn", ".tres", ".godot", ".import", ".cfg", ".gdshader"}
RESOURCE = re.compile(r'res://([^"\s\)\],;]+)')
DEFINITION = re.compile(r'^(?:static\s+)?(func|signal)\s+(\w+)')
CLASS = re.compile(r'^class_name\s+(\w+)', re.M)
MARKDOWN_LINK = re.compile(r'\]\((?:<([^>]+)>|([^\s)]+))\)')
ASSET_GROUPS = {".jpg": "image", ".jpeg": "image", ".png": "image", ".svg": "image",
                ".webp": "image", ".wav": "audio", ".ogg": "audio", ".mp3": "audio",
                ".mp4": "video", ".glb": "model", ".res": "model", ".blend": "model", ".ttf": "font"}


def indexed_files():
    raw = subprocess.check_output(["git", "ls-files", "--stage", "-z"], cwd=ROOT)
    files = {}
    for entry in raw.rstrip(b"\0").split(b"\0"):
        meta, name = entry.split(b"\t", 1)
        mode, digest, stage = meta.decode().split()
        if stage != "0":
            raise ValueError("Resolve the Git index conflicts before refreshing Graphify")
        path = name.decode("utf-8")
        if not path.startswith("graphify-out/"):
            files[path] = digest
    return files


def blobs(files):
    selected = {name: digest for name, digest in files.items()
                if PurePosixPath(name).suffix.lower() in NATIVE | GODOT}
    texts = {}
    with subprocess.Popen(["git", "cat-file", "--batch"], cwd=ROOT,
                          stdin=subprocess.PIPE, stdout=subprocess.PIPE) as git:
        for name, digest in selected.items():
            git.stdin.write((digest + "\n").encode())
            git.stdin.flush()
            _, kind, size = git.stdout.readline().split()
            if kind != b"blob":
                raise ValueError(name)
            content = git.stdout.read(int(size))
            git.stdout.read(1)
            texts[name] = content.decode("utf-8-sig", errors="replace")
        git.stdin.close()
    return texts


def native_graph(texts):
    tool = shutil.which("graphify")
    if not tool:
        raise SystemExit("Install Graphify with uv tool install --python 3.12 graphifyy==0.9.129")
    with tempfile.TemporaryDirectory(prefix="odlozene-spisy-graphify-") as tmp:
        base = Path(tmp)
        for name, value in texts.items():
            if PurePosixPath(name).suffix.lower() not in NATIVE:
                continue
            dst = base / name
            dst.parent.mkdir(parents=True, exist_ok=True)
            dst.write_text(value, encoding="utf-8")
        subprocess.run([tool, "update", ".", "--no-cluster"], cwd=base, check=True,
                       env={**os.environ, "PYTHONUTF8": "1"})
        return json.loads((base / "graphify-out" / "graph.json").read_text(encoding="utf-8"))


def build():
    files = indexed_files()
    texts = blobs(files)
    graph = native_graph(texts)
    nodes = {n["id"]: n for n in graph["nodes"]}
    edges = {}
    for edge in graph["links"]:
        edges[(edge["source"], edge["target"], edge.get("relation", ""))] = edge

    def node(key, label, kind, path, line=1, **metadata):
        nodes[key] = {"id": key, "label": label, "file_type": kind,
                      "source_file": path, "source_location": f"L{line}", **metadata}

    def link(a, b, relation, path, line=1):
        edges.setdefault((a, b, relation), {"source": a, "target": b, "relation": relation,
                         "source_file": path, "source_location": f"L{line}", "weight": 1.0,
                         "confidence": "EXTRACTED", "_origin": "project-index"})

    root = "project:odlozene-spisy"
    node(root, "Odložené spisy / Shelved Files", "project", "README.md")
    classes = {}
    for path, digest in files.items():
        key = "file:" + path
        ext = PurePosixPath(path).suffix.lower()
        kind = ASSET_GROUPS.get(ext, "code" if ext in GODOT else "file")
        node(key, path, kind, path, git_blob=digest)
        parent = root
        for directory in reversed(PurePosixPath(path).parents):
            if str(directory) == ".":
                continue
            folder = "dir:" + str(directory)
            if folder not in nodes:
                node(folder, str(directory) + "/", "directory", str(directory))
                link(parent, folder, "contains_directory", str(directory))
            parent = folder
        link(parent, key, "contains_file", path)
        if path.endswith(".gd") and (match := CLASS.search(texts[path])):
            classes[match[1]] = key
    for item in list(nodes.values()):
        path = item.get("source_file", "")
        if path in files and item["id"] != "file:" + path and not item["id"].startswith("project:"):
            link("file:" + path, item["id"], "indexes", path)
    for path, content in texts.items():
        file_id = "file:" + path
        ext = PurePosixPath(path).suffix.lower()
        owner = file_id
        for number, line in enumerate(content.splitlines(), 1):
            if ext in GODOT:
                if ext == ".gd" and line and not line.startswith((" ", "\t", "#")):
                    owner = file_id
                    if match := DEFINITION.match(line):
                        owner = f"gd:{path}::{match[2]}"
                        node(owner, match[2] + ("()" if match[1] == "func" else " [signal]"),
                             "code", path, number, node_kind=match[1])
                        link(file_id, owner, "defines", path, number)
                if line.lstrip().startswith("#"):
                    continue
                for target in RESOURCE.findall(line):
                    target = "src/" + target
                    if target in files:
                        link(owner, "file:" + target, "references_resource", path, number)
                if ext == ".gd":
                    code = re.sub(r'"[^"]*"|\x27[^\x27]*\x27|#.*', "", line)
                    for identifier in re.findall(r'\b[A-Z]\w*\b', code):
                        if identifier in classes and classes[identifier] != file_id:
                            link(owner, classes[identifier], "references_class", path, number)
            if ext == ".md":
                for m in MARKDOWN_LINK.finditer(line):
                    target = unquote((m[1] or m[2]).split("#")[0])
                    if not target:
                        continue
                    if target.startswith(("https://", "http://")):
                        url = "url:" + target
                        if url not in nodes:
                            node(url, target, "url", path, number)
                        link(file_id, url, "links_to", path, number)
                    else:
                        resolved = posixpath.normpath(posixpath.join(posixpath.dirname(path), target))
                        if resolved in files:
                            link(file_id, "file:" + resolved, "documents", path, number)
    for a, b, _ in edges:
        for endpoint in (a, b):
            if endpoint not in nodes:
                node(endpoint, endpoint, "dependency", "")
    graph["nodes"] = [nodes[k] for k in sorted(nodes)]
    graph["links"] = [edges[k] for k in sorted(edges)]
    graph["project_index"] = {"repository": "Rhazux/3D-Horror-Game", "tracked_files": len(files),
                              "manifest_sha256": hashlib.sha256(json.dumps(files, sort_keys=True).encode()).hexdigest()}
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=OUTPUT.parent, delete=False) as f:
        json.dump(graph, f, ensure_ascii=False, separators=(",", ":"), sort_keys=True)
        f.write("\n")
    os.replace(f.name, OUTPUT)
    print(f"{OUTPUT}: {len(files)} tracked files, {len(nodes)} nodes, {len(edges)} edges")


if __name__ == "__main__":
    build()
