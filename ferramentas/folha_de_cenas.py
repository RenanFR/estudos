import os
import pathlib
import shutil
import subprocess
import sys

COLUNAS, LINHAS = 4, 6
LARGURA, ALTURA = 640, 360


def ultimos_quadros(pasta):
    pasta = pathlib.Path(pasta)
    por_cena = {}
    for arquivo in sorted(pasta.glob("c*_q.png")):
        por_cena[arquivo.name.split("_")[0]] = arquivo
    return [por_cena[chave] for chave in sorted(por_cena)]


def conferir_render_completo(pasta, quadros):
    declarado = pathlib.Path(pasta) / "cenas_esperadas.txt"
    if not declarado.exists():
        print(
            "atenção: esta pasta não diz quantas cenas deveria ter, então não dá "
            "para saber se o render terminou. Renderize de novo com a versão atual "
            "do motor antes de confiar nesta folha."
        )
        return
    esperadas = int(declarado.read_text(encoding="utf-8").strip())
    if len(quadros) < esperadas:
        print(
            f"ATENÇÃO: o render está incompleto. A folha traz {len(quadros)} cenas "
            f"de {esperadas}, então {esperadas - len(quadros)} cenas não foram "
            "renderizadas e não aparecem aqui. Revisar esta folha vai dar a "
            "impressão falsa de ter conferido a aula inteira. Renderize de novo "
            "antes de revisar."
        )


def montar(pasta, destino):
    quadros = ultimos_quadros(pasta)
    if not quadros:
        raise SystemExit(f"nenhum quadro renderizado em {pasta}")
    conferir_render_completo(pasta, quadros)
    trabalho = pathlib.Path(destino).parent / f"folha_trabalho_{os.getpid()}"
    if trabalho.exists():
        shutil.rmtree(trabalho)
    trabalho.mkdir(parents=True)

    por_folha = COLUNAS * LINHAS
    saidas = []
    for numero, comeco in enumerate(range(0, len(quadros), por_folha), start=1):
        fatia = quadros[comeco : comeco + por_folha]
        for ordem, quadro in enumerate(fatia):
            shutil.copy(quadro, trabalho / f"q{ordem:03d}.png")
        saida = (
            pathlib.Path(destino)
            if len(quadros) <= por_folha
            else pathlib.Path(destino).with_name(
                f"{pathlib.Path(destino).stem}_{numero}.png"
            )
        )
        subprocess.run(
            [
                "ffmpeg", "-v", "error", "-framerate", "1", "-i",
                str(trabalho / "q%03d.png"), "-vf",
                f"scale={LARGURA}:{ALTURA},tile={COLUNAS}x{LINHAS}:padding=8:margin=8:color=#1A1F33",
                "-frames:v", "1", "-y", str(saida),
            ],
            check=True,
        )
        saidas.append(saida)
        for antigo in trabalho.glob("q*.png"):
            antigo.unlink()
        print(f"cenas {comeco + 1} a {comeco + len(fatia)} em {saida}")
    shutil.rmtree(trabalho)
    return saidas


if __name__ == "__main__":
    montar(sys.argv[1], sys.argv[2])
