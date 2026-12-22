import contextlib
import fcntl
import hashlib
import json
import pathlib
import sys
import subprocess
import urllib.request

RAIZ = pathlib.Path(__file__).resolve().parent / "imagens"
ARQUIVOS = RAIZ / "arquivos"
CATALOGO = RAIZ / "catalogo.json"
TRAVA = RAIZ / "catalogo.trava"
AGENTE = "estudos-app/1.0"
EXTENSOES = {
    "image/jpeg": ".jpg",
    "image/png": ".png",
    "image/webp": ".webp",
    "image/gif": ".gif",
}


@contextlib.contextmanager
def exclusivo():
    TRAVA.touch(exist_ok=True)
    with open(TRAVA, "r+") as porta:
        fcntl.flock(porta, fcntl.LOCK_EX)
        try:
            yield
        finally:
            fcntl.flock(porta, fcntl.LOCK_UN)


def catalogo():
    return json.loads(CATALOGO.read_text(encoding="utf-8"))


def gravar(dados):
    CATALOGO.write_text(
        json.dumps(dados, ensure_ascii=False, indent=2, sort_keys=True) + "\n",
        encoding="utf-8",
    )


def baixar(chave, entrada):
    pedido = urllib.request.Request(entrada["url"], headers={"User-Agent": AGENTE})
    with urllib.request.urlopen(pedido, timeout=60) as resposta:
        conteudo = resposta.read()
        tipo = resposta.headers.get("Content-Type", "").split(";")[0].strip()
    if not conteudo:
        raise SystemExit(f"a imagem {chave} voltou vazia de {entrada['url']}")
    extensao = EXTENSOES.get(tipo)
    if extensao is None:
        raise SystemExit(f"a imagem {chave} voltou como {tipo or 'tipo desconhecido'}")
    destino = ARQUIVOS / f"{chave}{extensao}"
    destino.write_bytes(conteudo)
    return destino, hashlib.sha256(conteudo).hexdigest()[:16]


def caminho(chave):
    dados = catalogo()
    if chave not in dados:
        raise SystemExit(f"a imagem {chave} não está no catálogo")
    entrada = dados[chave]
    guardado = entrada.get("arquivo")
    if guardado and (ARQUIVOS / guardado).exists():
        return ARQUIVOS / guardado
    destino, impressao = baixar(chave, entrada)
    with exclusivo():
        dados = catalogo()
        dados.setdefault(chave, entrada)
        dados[chave]["arquivo"] = destino.name
        dados[chave]["impressao"] = impressao
        gravar(dados)
    return destino


def existe(chave):
    return chave in catalogo()


def marcacao(chave, classes=""):
    local = caminho(chave)
    return f"<img class='picto imagem_real {classes}' src='file://{local}'>"


def adicionar(chave, url, autor="", origem="", descricao=""):
    with exclusivo():
        dados = catalogo()
        dados[chave] = {
            "url": url,
            "autor": autor,
            "origem": origem or url,
            "descricao": descricao,
        }
        gravar(dados)
    local = caminho(chave)
    print(f"{chave}: {local.name}, {local.stat().st_size // 1024} KB")


PALCO = "0x0D0F1A"


def contraste(arquivo, fundo):
    saida = subprocess.run(
        [
            "ffmpeg", "-v", "error",
            "-f", "lavfi", "-i", f"color=c={fundo}:s=400x280",
            "-f", "lavfi", "-i", f"color=c={fundo}:s=400x280",
            "-i", str(arquivo),
            "-filter_complex",
            "[2:v]scale=400:280:force_original_aspect_ratio=decrease[fg];"
            "[0:v][fg]overlay=(W-w)/2:(H-h)/2[vis];"
            "[vis][1:v]blend=all_mode=difference,signalstats,metadata=print:file=-",
            "-frames:v", "1", "-f", "null", "-",
        ],
        capture_output=True, text=True,
    ).stdout
    for linha in saida.splitlines():
        if "YAVG=" in linha:
            return float(linha.split("YAVG=")[1].split()[0])
    return 0.0


def tem_alfa(arquivo):
    pix = subprocess.run(
        ["ffprobe", "-v", "error", "-select_streams", "v:0",
         "-show_entries", "stream=pix_fmt", "-of", "csv=p=0", str(arquivo)],
        capture_output=True, text=True,
    ).stdout.strip()
    return pix in ("rgba", "pal8", "ya8", "yuva420p", "argb", "abgr", "bgra")


def clarear(limite=30.0):
    dados = catalogo()
    trocadas = []
    for chave in sorted(dados):
        nome = dados[chave].get("arquivo")
        if not nome:
            continue
        arquivo = ARQUIVOS / nome
        if not arquivo.exists() or not tem_alfa(arquivo):
            continue
        no_escuro = contraste(arquivo, PALCO)
        if no_escuro >= limite:
            continue
        claro = ARQUIVOS / f"{chave}-claro.jpg"
        subprocess.run(
            ["ffmpeg", "-v", "error",
             "-f", "lavfi", "-i", "color=c=white:s=1200x840",
             "-i", str(arquivo),
             "-filter_complex",
             "[1:v]scale=1120:760:force_original_aspect_ratio=decrease[fg];"
             "[0:v][fg]overlay=(W-w)/2:(H-h)/2",
             "-frames:v", "1", "-q:v", "3", "-y", str(claro)],
            check=True, capture_output=True,
        )
        no_branco = contraste(claro, PALCO)
        if no_branco > no_escuro:
            dados[chave]["arquivo"] = claro.name
            dados[chave]["fundo"] = "clareado para não sumir no palco escuro"
            trocadas.append((chave, no_escuro, no_branco))
        else:
            claro.unlink()
    if trocadas:
        with exclusivo():
            atual = catalogo()
            for chave, _, _ in trocadas:
                atual[chave]["arquivo"] = dados[chave]["arquivo"]
                atual[chave]["fundo"] = dados[chave]["fundo"]
            gravar(atual)
    print(f"{len(trocadas)} imagens clareadas")
    for chave, antes, depois in trocadas:
        print(f"  {chave}: {antes:.1f} -> {depois:.1f}")


if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "adicionar":
        campos = dict(parte.split("=", 1) for parte in sys.argv[4:] if "=" in parte)
        adicionar(
            sys.argv[2],
            sys.argv[3],
            autor=campos.get("autor", ""),
            origem=campos.get("origem", ""),
            descricao=campos.get("descricao", ""),
        )
    elif len(sys.argv) >= 2 and sys.argv[1] == "clarear":
        clarear()
    elif len(sys.argv) >= 2 and sys.argv[1] == "conferir":
        dados = catalogo()
        faltando = []
        for chave in sorted(dados):
            arquivo = dados[chave].get("arquivo")
            if not arquivo or not (ARQUIVOS / arquivo).exists():
                faltando.append(chave)
        print(f"{len(dados)} imagens no catálogo, {len(faltando)} sem arquivo local")
        for chave in faltando:
            print(f"  falta baixar: {chave}")
    else:
        print("uso: imagens.py adicionar <chave> <url> [autor=..] [origem=..] [descricao=..]")
        print("     imagens.py conferir")
