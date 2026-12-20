import json
import pathlib
import subprocess
import sys
import uuid

RAIZ = pathlib.Path(__file__).resolve().parent.parent
BALDE = "agama-tec.appspot.com"
PASTAS = {
    "tema": "estudos/trf3/aulas",
    "entrevista": "estudos/entrevistas",
}


def base_publica(pasta):
    return (
        f"https://firebasestorage.googleapis.com/v0/b/{BALDE}/o/"
        f"{pasta.replace('/', '%2F')}%2F"
    )


def enviar(local, nome, token, pasta):
    subprocess.run(
        [
            "gsutil",
            "-h",
            "Cache-Control:public, max-age=604800",
            "-h",
            f"x-goog-meta-firebaseStorageDownloadTokens:{token}",
            "cp",
            str(local),
            f"gs://{BALDE}/{pasta}/{nome}",
        ],
        capture_output=True,
        check=True,
    )


def publicar(descricao, tipo, alvo, capitulos, nome):
    pasta = PASTAS[tipo]
    base = base_publica(pasta)
    video = pathlib.Path(descricao["saida"])
    poster = video.with_suffix(".jpg")
    meio = capitulos[len(capitulos) // 2]["t"] if len(capitulos) > 2 else 5
    subprocess.run(
        [
            "ffmpeg",
            "-v",
            "error",
            "-ss",
            str(meio + 5),
            "-i",
            str(video),
            "-frames:v",
            "1",
            "-y",
            str(poster),
        ],
        check=True,
    )

    token = str(uuid.uuid4())
    enviar(video, f"{nome}.mp4", token, pasta)
    enviar(poster, f"{nome}.jpg", token, pasta)

    duracao = subprocess.run(
        [
            "ffprobe",
            "-v",
            "error",
            "-show_entries",
            "format=duration",
            "-of",
            "csv=p=0",
            str(video),
        ],
        capture_output=True,
        text=True,
        check=True,
    ).stdout.strip()

    pasta_de_dados = "temas" if tipo == "tema" else "entrevistas"
    chave = "video" if tipo == "tema" else "aula"
    caminho = RAIZ / "assets" / "data" / pasta_de_dados / f"{alvo}.json"
    dados = json.loads(caminho.read_text(encoding="utf-8"))
    dados[chave] = {
        "url": f"{base}{nome}.mp4?alt=media&token={token}",
        "poster": f"{base}{nome}.jpg?alt=media&token={token}",
        "duracao": f"{round(float(duracao) / 60)} min",
        "capitulos": capitulos,
    }
    caminho.write_text(
        json.dumps(dados, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(f"{alvo}: {nome}.mp4 no ar, {round(float(duracao) / 60)} min")


if __name__ == "__main__":
    import cenas
    import gerar_video_aula

    descricao = json.loads(
        pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
    )
    tipo, alvo = (
        sys.argv[2].split(":", 1) if ":" in sys.argv[2] else ("tema", sys.argv[2])
    )
    nome = sys.argv[3]
    pasta = f"/private/tmp/claude-501/s/752776957142/scratchpad/video-{nome}"
    if descricao.get("cenas"):
        capitulos = cenas.montar(descricao, pasta)
    else:
        capitulos = gerar_video_aula.gerar(descricao, pasta)
    capitulos = [
        {"titulo": item["titulo"], "t": item["segundos"]} for item in capitulos
    ]
    publicar(descricao, tipo, alvo, capitulos, nome)
