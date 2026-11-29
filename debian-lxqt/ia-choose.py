#!/usr/bin/env python3
"""Choose and download a local AI model. Runs after install or via ia-setup."""
import json
import os
import shutil
import subprocess
import sys
import urllib.request
from pathlib import Path

ROOT = Path("/var/lib/xorriso-model")
MODELS = {
    "minicpm": {
        "name": "MiniCPM-V 4.7 1B",
        "desc": "Leve (~670 MB). Bom para PCs com 4-8 GB de RAM.",
        "file": "MiniCPM-V-4_7-1B-Q4_K_M.gguf",
        "url": "https://huggingface.co/openbmb/MiniCPM-V-4.7-1B-gguf/resolve/main/MiniCPM-V-4_7-1B-Q4_K_M.gguf",
        "alias": "MiniCPM-V-4.7-1B",
    },
    "qwen3-4b": {
        "name": "Qwen3 4B",
        "desc": "Melhor qualidade (~2.5 GB). Precisa de 8 GB+ de RAM.",
        "file": "Qwen3-4B-Q4_K_M.gguf",
        "url": "https://huggingface.co/Qwen/Qwen3-4B-GGUF/resolve/main/Qwen3-4B-Q4_K_M.gguf",
        "alias": "Qwen3-4B",
    },
}

def choose_gui():
    try:
        import tkinter as tk
        from tkinter import ttk, messagebox
    except ImportError:
        return choose_text()

    result = {"choice": None}

    def on_ok():
        sel = listbox.curselection()
        if not sel:
            messagebox.showwarning("Escolha", "Selecione um modelo.")
            return
        key = list(MODELS.keys())[sel[0]]
        result["choice"] = key
        root.destroy()

    def on_skip():
        result["choice"] = "skip"
        root.destroy()

    root = tk.Tk()
    root.title("xorriso - Escolher IA local")
    root.geometry("480x280")
    ttk.Label(root, text="Escolha o modelo de IA para instalar:", font=("Sans", 12)).pack(pady=10)
    listbox = tk.Listbox(root, height=6, font=("Sans", 10))
    for key, info in MODELS.items():
        listbox.insert(tk.END, f"{info['name']}  -  {info['desc']}")
    listbox.pack(fill=tk.BOTH, expand=True, padx=20, pady=5)
    listbox.selection_set(0)
    btn = ttk.Frame(root)
    btn.pack(pady=10)
    ttk.Button(btn, text="Instalar", command=on_ok).pack(side=tk.LEFT, padx=5)
    ttk.Button(btn, text="Pular", command=on_skip).pack(side=tk.LEFT, padx=5)
    root.mainloop()
    return result["choice"]

def choose_text():
    print("Escolha o modelo de IA:")
    for i, (key, info) in enumerate(MODELS.items(), 1):
        print(f"  {i}) {info['name']} - {info['desc']}")
    print("  0) Pular")
    while True:
        try:
            n = input("Numero: ").strip()
            if n == "0":
                return "skip"
            idx = int(n) - 1
            if 0 <= idx < len(MODELS):
                return list(MODELS.keys())[idx]
        except (ValueError, EOFError):
            pass
        print("Opcao invalida.")

def download(key):
    info = MODELS[key]
    ROOT.mkdir(parents=True, exist_ok=True)
    dest = ROOT / info["file"]
    print(f"Baixando {info['name']}...")
    print(f"URL: {info['url']}")
    tmp = dest.with_suffix(".part")
    def progress(block, block_size, total):
        if total > 0:
            done = min(block * block_size, total)
            pct = done * 100 // total
            mb = done / (1024 * 1024)
            total_mb = total / (1024 * 1024)
            print(f"\r  {pct:3d}%  {mb:.1f} / {total_mb:.1f} MB", end="", flush=True)
    try:
        urllib.request.urlretrieve(info["url"], tmp, reporthook=progress)
        print()
        tmp.replace(dest)
    except Exception as exc:
        print(f"Falha no download: {exc}", file=sys.stderr)
        if tmp.exists():
            tmp.unlink()
        return False
    manifest = {
        "repo": "local",
        "revision": "manual",
        "quant": "Q4_K_M",
        "alias": info["alias"],
        "files": {info["file"]: {"size": dest.stat().st_size, "sha256": "manual"}},
    }
    (ROOT / "model.json").write_text(json.dumps(manifest, indent=2) + "\n")
    # Make readable by the desktop user so ia can start the server directly.
    dest.chmod(0o644)
    (ROOT / "model.json").chmod(0o644)
    try:
        ROOT.chmod(0o755)
        # Give the model service user ownership so systemd can read it.
        import pwd, grp
        uid = pwd.getpwnam("xorriso-model").pw_uid
        gid = grp.getgrnam("xorriso-model").gr_gid
        os.chown(ROOT, uid, gid)
        os.chown(dest, uid, gid)
        os.chown(ROOT / "model.json", uid, gid)
    except (KeyError, OSError):
        pass
    print(f"Modelo instalado em {dest}")
    return True

def main():
    if os.geteuid() != 0 and not os.access(ROOT, os.W_OK):
        print("Rode com sudo para instalar o modelo.", file=sys.stderr)
        sys.exit(1)
    choice = choose_gui()
    if choice in (None, "skip"):
        print("Instalacao da IA pulada. Rode 'ia-setup' depois.")
        return 0
    if download(choice):
        print("Pronto. Use o comando: ia")
        return 0
    return 1

if __name__ == "__main__":
    sys.exit(main())
