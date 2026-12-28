"""Lightweight HTTP sidecar keeping VieNeu-TTS v3 Turbo warm in RAM for VietSTEM Studio.

Usage:
    C:\\Users\\hoang\\tools\\vieneu-tts\\.venv\\Scripts\\python.exe scripts\\vieneu_sidecar.py --port 48220
"""
from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

os.environ.setdefault("PYTHONIOENCODING", "utf-8")
SAMPLE_RATE = 48_000
FFMPEG = shutil.which("ffmpeg") or r"C:\Users\hoang\source\FFmpeg\bin\ffmpeg.exe"

_tts = None
_lock = threading.RLock()


def get_tts():
    global _tts
    with _lock:
        if _tts is None:
            from vieneu import Vieneu
            _tts = Vieneu(max_batch_size=16)
            voices_dir = Path(r"C:\Users\hoang\tools\vieneu-tts\voices")
            if voices_dir.exists():
                for ref in sorted(voices_dir.glob("*.wav")):
                    _tts.add_voice(ref.stem, str(ref))
        return _tts


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        sys.stderr.write(f"[vieneu-sidecar] {fmt % args}\n")

    def _send_json(self, code: int, obj: dict):
        body = json.dumps(obj, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/health":
            self._send_json(200, {"ok": True, "loaded": _tts is not None})
            return
        if self.path == "/v1/voices":
            try:
                found = get_tts().list_preset_voices()
                voices = [{"id": vid, "label": label} for label, vid in found]
                self._send_json(200, {"voices": voices})
            except Exception as exc:
                self._send_json(500, {"error": str(exc)})
            return
        self._send_json(404, {"error": "not found"})

    def do_POST(self):
        if self.path != "/v1/tts":
            self._send_json(404, {"error": "not found"})
            return
        try:
            import soundfile as sf

            length = int(self.headers.get("Content-Length", "0"))
            req = json.loads(self.rfile.read(length).decode("utf-8"))
            text = (req.get("text") or "").strip()
            voice = req.get("voice") or None
            speed = float(req.get("speed") or 1.0)
            output_path = req.get("outputPath") or ""
            if not text:
                self._send_json(400, {"error": "text is required"})
                return

            engine = get_tts()
            with _lock:
                wav = engine.infer(text, voice=voice)

            with tempfile.TemporaryDirectory() as tmp:
                raw = Path(tmp) / "raw.wav"
                sf.write(raw, wav, SAMPLE_RATE)
                if output_path:
                    out = Path(output_path)
                    out.parent.mkdir(parents=True, exist_ok=True)
                    if abs(speed - 1.0) < 1e-3:
                        shutil.copyfile(raw, out)
                    else:
                        subprocess.run(
                            [FFMPEG, "-y", "-v", "error", "-i", str(raw), "-filter:a", f"atempo={speed}", str(out)],
                            check=True,
                        )
                    self._send_json(200, {"ok": True, "outputPath": str(out), "sampleRate": SAMPLE_RATE})
                else:
                    data = raw.read_bytes()
                    self.send_response(200)
                    self.send_header("Content-Type", "audio/wav")
                    self.send_header("Content-Length", str(len(data)))
                    self.end_headers()
                    self.wfile.write(data)
        except Exception as exc:
            self._send_json(500, {"error": str(exc)})


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, default=48220)
    parser.add_argument("--preload", action="store_true")
    args = parser.parse_args()
    if args.preload:
        get_tts()
    server = ThreadingHTTPServer(("127.0.0.1", args.port), Handler)
    sys.stderr.write(f"[vieneu-sidecar] listening on http://127.0.0.1:{args.port}\n")
    server.serve_forever()


if __name__ == "__main__":
    main()
