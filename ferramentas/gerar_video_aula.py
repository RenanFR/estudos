import html
import json
import pathlib
import shutil
import subprocess
import sys

RAIZ = pathlib.Path(__file__).resolve().parent.parent
DIAGRAMAS = RAIZ / "assets" / "diagramas"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

ESTILO = """
html, body { margin: 0; padding: 0; width: 1920px; height: 1080px; background: #0D0F1A; }
body {
  color: #EEF0F7;
  font-family: -apple-system, 'Helvetica Neue', Arial, sans-serif;
  box-sizing: border-box;
  padding: 96px 120px;
  display: flex;
  flex-direction: column;
}
.cabecalho { font-size: 26px; color: #9AA2BD; letter-spacing: 1px; margin-bottom: 40px; }
.titulo { font-size: 78px; font-weight: 700; letter-spacing: -2px; line-height: 1.05; }
.rotulo { font-size: 30px; color: #A897FF; font-weight: 600; margin-bottom: 18px; }
ul { margin: 48px 0 0 0; padding: 0; list-style: none; }
li { font-size: 40px; line-height: 1.5; margin-bottom: 26px; padding-left: 44px; position: relative; }
li:before {
  content: ''; position: absolute; left: 0; top: 24px;
  width: 20px; height: 3px; background: #7F6CF4;
}
strong { color: #A897FF; font-weight: 600; }
.capa { justify-content: center; }
.capa .titulo { font-size: 118px; }
.capa .rotulo { font-size: 34px; }
.capa .nota { font-size: 32px; color: #9AA2BD; margin-top: 28px; }
.diagrama { display: flex; align-items: center; justify-content: center; flex: 1; }
.diagrama svg { width: 1560px; height: auto; }
"""


def marcar(texto):
    partes = html.escape(texto).split("**")
    saida = []
    for indice, parte in enumerate(partes):
        saida.append(f"<strong>{parte}</strong>" if indice % 2 else parte)
    return "".join(saida)


def pagina(corpo, classe=""):
    return (
        "<!doctype html><html><head><meta charset='utf-8'>"
        f"<style>{ESTILO}</style></head><body class='{classe}'>{corpo}</body></html>"
    )


def html_do_slide(slide, aula):
    if slide.get("capa"):
        return pagina(
            f"<div class='rotulo'>{marcar(aula['cabecalho'])}</div>"
            f"<div class='titulo'>{marcar(slide['titulo'])}</div>"
            f"<div class='nota'>{marcar(slide.get('nota', ''))}</div>",
            "capa",
        )
    if slide.get("diagrama"):
        svg = (DIAGRAMAS / slide["diagrama"]).read_text(encoding="utf-8")
        svg = svg.split("?>")[-1]
        return pagina(
            f"<div class='cabecalho'>{marcar(aula['cabecalho'])}</div>"
            f"<div class='diagrama'>{svg}</div>"
        )
    itens = "".join(f"<li>{marcar(linha)}</li>" for linha in slide.get("linhas", []))
    rotulo = (
        f"<div class='rotulo'>{marcar(slide['rotulo'])}</div>"
        if slide.get("rotulo")
        else ""
    )
    return pagina(
        f"<div class='cabecalho'>{marcar(aula['cabecalho'])}</div>"
        f"{rotulo}<div class='titulo'>{marcar(slide['titulo'])}</div><ul>{itens}</ul>"
    )


def duracao_do_audio(caminho):
    saida = subprocess.run(
        [
            "ffprobe",
            "-v",
            "error",
            "-show_entries",
            "format=duration",
            "-of",
            "csv=p=0",
            str(caminho),
        ],
        capture_output=True,
        text=True,
        check=True,
    )
    return float(saida.stdout.strip())


def inicios(aula, duracao):
    roteiro = pathlib.Path(aula["roteiro"]).read_text(encoding="utf-8")
    trecho = aula.get("trecho")
    if trecho:
        comeco = roteiro.index(trecho["de"]) if trecho.get("de") else 0
        fim = (
            roteiro.index(trecho["ate"]) if trecho.get("ate") else len(roteiro)
        )
        roteiro = roteiro[comeco:fim]
    total = len(roteiro)
    tempos = []
    for slide in aula["slides"]:
        if slide.get("segundos") is not None:
            tempos.append(float(slide["segundos"]))
            continue
        marca = slide.get("marca")
        if marca is None:
            tempos.append(0.0)
            continue
        ocorrencias = roteiro.count(marca)
        if ocorrencias != 1:
            raise SystemExit(
                f"a marca '{marca[:48]}' aparece {ocorrencias} vezes no roteiro"
            )
        tempos.append(roteiro.index(marca) / total * duracao)
    for anterior, seguinte in zip(tempos, tempos[1:]):
        if seguinte <= anterior:
            raise SystemExit("as marcas estão fora de ordem no roteiro")
    return tempos


def gerar(aula, pasta):
    pasta = pathlib.Path(pasta)
    if pasta.exists():
        shutil.rmtree(pasta)
    pasta.mkdir(parents=True)

    duracao = duracao_do_audio(aula["audio"])
    tempos = inicios(aula, duracao)
    fins = tempos[1:] + [duracao]

    entradas = []
    filtros = []
    for indice, slide in enumerate(aula["slides"]):
        origem = pasta / f"slide{indice:02d}.html"
        imagem = pasta / f"slide{indice:02d}.png"
        origem.write_text(html_do_slide(slide, aula), encoding="utf-8")
        subprocess.run(
            [
                CHROME,
                "--headless",
                "--disable-gpu",
                "--hide-scrollbars",
                f"--screenshot={imagem}",
                "--window-size=1920,1080",
                str(origem),
            ],
            capture_output=True,
            check=True,
        )
        if not imagem.exists():
            raise SystemExit(f"o slide {indice} não foi renderizado")
        segundos = max(fins[indice] - tempos[indice], 1.0)
        entradas.extend(
            ["-loop", "1", "-t", f"{segundos:.3f}", "-i", str(imagem)]
        )
        filtros.append(f"[{indice}:v]")
        print(
            f"slide {indice:02d} entra em {int(tempos[indice] // 60):02d}:"
            f"{int(tempos[indice] % 60):02d} e dura {segundos:.0f}s"
        )

    quantidade = len(aula["slides"])
    saida = pathlib.Path(aula["saida"])
    subprocess.run(
        [
            "ffmpeg",
            "-y",
            *entradas,
            "-i",
            str(aula["audio"]),
            "-filter_complex",
            "".join(filtros) + f"concat=n={quantidade}:v=1:a=0[v]",
            "-map",
            "[v]",
            "-map",
            f"{quantidade}:a",
            "-c:v",
            "libx264",
            "-preset",
            "medium",
            "-crf",
            "22",
            "-pix_fmt",
            "yuv420p",
            "-r",
            "2",
            "-c:a",
            "aac",
            "-b:a",
            "128k",
            "-t",
            f"{duracao:.3f}",
            str(saida),
        ],
        capture_output=True,
        check=True,
    )
    print(f"vídeo: {saida} ({saida.stat().st_size / 1048576:.1f} MB)")
    capitulos = [
        {
            "titulo": slide["titulo"],
            "segundos": round(tempos[indice]),
        }
        for indice, slide in enumerate(aula["slides"])
    ]
    print(json.dumps(capitulos, ensure_ascii=False, indent=2))
    return capitulos


if __name__ == "__main__":
    descricao = json.loads(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"))
    gerar(descricao, sys.argv[2])
