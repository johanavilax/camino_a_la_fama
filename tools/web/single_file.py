#!/usr/bin/env python3
"""Junta la exportación web en un solo .html que se abre con doble clic, sin servidor.

    python3 tools/web/single_file.py CARPETA_EXPORTADA SALIDA.html

Mete dentro del .html el motor (comprimido), el juego y los scripts de audio en base64, y hace
que el cargador de Godot los tome de ahí en vez de pedirlos por la red.
"""
import base64
import gzip
import pathlib
import sys

LOADER = """
<script>
// Los archivos del juego van dentro de esta página (los <script type="text/plain"> de arriba).
(() => {
	const bytes = async (el) => {
		const r = await fetch('data:application/octet-stream;base64,' + el.textContent);
		el.remove();
		return el.dataset.gzip ? new Response(r.body.pipeThrough(new DecompressionStream('gzip'))) : r;
	};
	const find = (url) => document.querySelector('script[data-file="' + String(url).split('/').pop() + '"]');
	const realFetch = window.fetch.bind(window);
	window.fetch = async (url, options) => {
		const el = find(url.url || url);
		if (!el) return realFetch(url, options);
		const type = el.dataset.file.endsWith('.wasm') ? 'application/wasm' : 'application/octet-stream';
		return new Response(await (await bytes(el)).arrayBuffer(), { headers: { 'Content-Type': type } });
	};
	if (window.AudioWorklet) {
		const add = AudioWorklet.prototype.addModule;
		AudioWorklet.prototype.addModule = async function (url, options) {
			const el = find(url);
			if (!el) return add.call(this, url, options);
			const code = await (await bytes(el)).arrayBuffer();
			const text = encodeURIComponent(new TextDecoder().decode(code));
			// data: y no blob:, porque al abrir con doble clic el navegador no deja cargar un blob aquí
			return add.call(this, 'data:text/javascript;charset=utf-8,' + text, options);
		};
	}
})();
</script>
"""


def embed(path: pathlib.Path) -> str:
    data = path.read_bytes()
    zipped = path.suffix == ".wasm"
    if zipped:
        data = gzip.compress(data, 9, mtime=0)
    flag = ' data-gzip="1"' if zipped else ""
    return f'<script type="text/plain" data-file="{path.name}"{flag}>{base64.b64encode(data).decode()}</script>\n'


def main() -> None:
    folder, out = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
    html = (folder / "index.html").read_text()
    engine = (folder / "index.js").read_text().replace("</script", "<\\/script")
    tag = '<script src="index.js"></script>'
    if html.count(tag) != 1:
        sys.exit("No encontré la línea que carga index.js en index.html")
    files = [folder / "index.wasm", folder / "index.pck", *sorted(folder.glob("index.audio*.js"))]
    parts = "".join(embed(f) for f in files) + LOADER + "<script>" + engine + "</script>"
    out.write_text(html.replace(tag, parts))
    print(f"{out} ({out.stat().st_size / 1e6:.0f} MB)")


if __name__ == "__main__":
    main()
