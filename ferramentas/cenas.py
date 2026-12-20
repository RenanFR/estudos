import html
import json
import pathlib
import shutil
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import linha_do_tempo

CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
LARGURA, ALTURA = 1920, 1080
POR_CAPTURA = 8

ESTILO = """
* { box-sizing: border-box; }
html, body { margin: 0; padding: 0; background: #0D0F1A; }
body { font-family: -apple-system, 'Helvetica Neue', Arial, sans-serif; color: #EEF0F7; }
.quadro {
  width: 1920px; height: 1080px; padding: 72px 110px;
  display: flex; flex-direction: column; position: relative; overflow: hidden;
}
.quadro:after {
  content: ''; position: absolute; left: -340px; top: -280px; width: 900px; height: 900px;
  background: radial-gradient(circle, rgba(127,108,244,0.17), rgba(13,15,26,0) 68%);
}
.cabecalho { font-size: 24px; color: #7E87A8; letter-spacing: 1.4px; text-transform: uppercase; }
.rotulo { font-size: 28px; color: #A897FF; font-weight: 700; margin-top: 30px; }
.titulo { font-size: 66px; font-weight: 700; letter-spacing: -1.6px; line-height: 1.04; margin-top: 10px; }
.palco { flex: 1; display: flex; align-items: center; justify-content: center; margin-top: 44px; position: relative; z-index: 1; }
.elemento { transition: none; }
.futuro { opacity: 0.16; }
.passado { opacity: 0.5; }
.ativo { opacity: 1; }

.cartao {
  background: #161A2E; border: 2px solid #232943; border-radius: 22px;
  padding: 30px 34px; display: flex; flex-direction: column; gap: 12px; justify-content: center;
}
.ativo.cartao { border-color: #7F6CF4; background: #1D2140; box-shadow: 0 0 0 6px rgba(127,108,244,0.14); }
.cartao .marca { font-size: 24px; color: #A897FF; font-weight: 700; letter-spacing: 0.6px; }
.cartao .nome { font-size: 40px; font-weight: 700; line-height: 1.12; }
.cartao .texto { font-size: 28px; color: #B6BDD6; line-height: 1.35; }

.palco.cartoes { align-items: stretch; }
.cartoes .grade { display: grid; gap: 26px; width: 100%; height: 100%; grid-auto-rows: 1fr; }
.cartoes .grade.c2 { grid-template-columns: repeat(2, 1fr); }
.cartoes .grade.c3 { grid-template-columns: repeat(3, 1fr); }
.cartoes .grade.c4 { grid-template-columns: repeat(4, 1fr); }

.piramide { flex-direction: column; justify-content: center; gap: 16px; }
.piramide .degrau {
  margin: 0 auto; background: #161A2E; border: 2px solid #232943; border-radius: 18px;
  padding: 22px 40px; display: flex; align-items: baseline; gap: 22px; justify-content: center;
}
.ativo.degrau { border-color: #7F6CF4; background: #1D2140; }
.degrau .nome { font-size: 40px; font-weight: 700; }
.degrau .texto { font-size: 26px; color: #B6BDD6; }

.fluxo { gap: 0; width: 100%; }
.fluxo .passo { flex: 1; }
.fluxo .seta { color: #4A5178; font-size: 44px; padding: 0 18px; }

.lista { flex-direction: column; justify-content: center; gap: 22px; width: 100%; }
.lista .linha { display: flex; gap: 26px; align-items: flex-start; width: 100%; }
.lista .numero {
  min-width: 62px; height: 62px; border-radius: 16px; background: #1B2039; color: #A897FF;
  font-size: 30px; font-weight: 700; display: flex; align-items: center; justify-content: center;
}
.ativo .numero { background: #7F6CF4; color: #0D0F1A; }
.lista .nome { font-size: 38px; font-weight: 600; line-height: 1.3; }
.lista .texto { font-size: 28px; color: #B6BDD6; line-height: 1.35; margin-top: 6px; }

.palco.contraste { align-items: stretch; }
.contraste { gap: 40px; width: 100%; }
.contraste .lado { flex: 1; display: flex; }
.contraste .lado > .cartao { flex: 1; }

.chips { flex-wrap: wrap; gap: 18px; align-content: center; width: 100%; }
.chips .chip {
  background: #161A2E; border: 2px solid #232943; border-radius: 999px;
  padding: 16px 30px; font-size: 32px; font-weight: 600;
}
.ativo.chip { border-color: #7F6CF4; background: #1D2140; color: #D7CDFF; }

.destaque { flex-direction: column; justify-content: center; text-align: center; gap: 28px; }
.destaque .frase { font-size: 104px; font-weight: 700; letter-spacing: -3px; line-height: 1.05; }
.destaque .apoio { font-size: 36px; color: #B6BDD6; }
.destaque .ativo .frase { color: #C7B8FF; }

.linha_do_tempo { width: 100%; align-items: stretch; }
.linha_do_tempo .trilho { display: flex; width: 100%; align-items: flex-start; }
.linha_do_tempo .marco { flex: 1; text-align: center; position: relative; padding-top: 54px; }
.linha_do_tempo .marco:before {
  content: ''; position: absolute; top: 18px; left: 0; right: 0; height: 4px; background: #232943;
}
.linha_do_tempo .marco:after {
  content: ''; position: absolute; top: 6px; left: 50%; margin-left: -14px;
  width: 28px; height: 28px; border-radius: 50%; background: #232943; border: 4px solid #0D0F1A;
}
.ativo.marco:after { background: #7F6CF4; }
.linha_do_tempo .quando { font-size: 34px; font-weight: 700; color: #A897FF; }
.linha_do_tempo .nome { font-size: 30px; margin-top: 10px; line-height: 1.25; }

.organograma { flex-direction: column; gap: 34px; align-items: center; width: 100%; }
.organograma .topo { width: 54%; }
.organograma .tronco { width: 4px; height: 44px; background: #232943; }
.organograma .filhos { display: flex; gap: 20px; width: 100%; position: relative; align-items: stretch; }
.organograma .filhos:before {
  content: ''; position: absolute; top: -24px; left: 8%; right: 8%; height: 4px; background: #232943;
}
.organograma .filhos > .cartao { flex: 1; }
.organograma .filhos > * { flex: 1; }

.camadas { flex-direction: column; gap: 18px; width: 100%; justify-content: center; }
.camadas .faixa {
  background: #161A2E; border: 2px solid #232943; border-left: 10px solid #39406A;
  border-radius: 14px; padding: 24px 34px;
}
.ativo.faixa { border-color: #7F6CF4; border-left-color: #7F6CF4; background: #1D2140; }
.camadas .nome { font-size: 38px; font-weight: 600; }
.camadas .texto { font-size: 27px; color: #B6BDD6; margin-top: 6px; }

.capa { justify-content: center; }
.capa .titulo { font-size: 118px; }
.capa .nota { font-size: 36px; color: #8E97B8; margin-top: 34px; }
strong { color: #C7B8FF; font-weight: 700; }
em { font-style: normal; color: #FFD79A; font-weight: 700; }
"""


def marcar(texto):
    partes = html.escape(texto or "").split("**")
    saida = []
    for indice, parte in enumerate(partes):
        saida.append(f"<strong>{parte}</strong>" if indice % 2 else parte)
    texto = "".join(saida)
    partes = texto.split("__")
    saida = []
    for indice, parte in enumerate(partes):
        saida.append(f"<em>{parte}</em>" if indice % 2 else parte)
    return "".join(saida)


def classe(indice, ativo):
    if indice == ativo:
        return "ativo"
    return "passado" if indice < ativo else "futuro"


def cartao(elemento, estado, extra=""):
    marca = (
        f"<div class='marca'>{marcar(elemento['rotulo'])}</div>"
        if elemento.get("rotulo")
        else ""
    )
    texto = (
        f"<div class='texto'>{marcar(elemento['texto'])}</div>"
        if elemento.get("texto")
        else ""
    )
    return (
        f"<div class='elemento cartao {estado} {extra}'>{marca}"
        f"<div class='nome'>{marcar(elemento['titulo'])}</div>{texto}</div>"
    )


def palco(cena, ativo):
    tipo = cena["tipo"]
    elementos = cena.get("elementos", [])

    if tipo == "cartoes":
        colunas = cena.get("colunas", 2)
        corpo = "".join(
            cartao(elemento, classe(indice, ativo))
            for indice, elemento in enumerate(elementos)
        )
        return f"<div class='palco cartoes'><div class='grade c{colunas}'>{corpo}</div></div>"

    if tipo == "piramide":
        degraus = []
        for indice in reversed(range(len(elementos))):
            elemento = elementos[indice]
            largura = 90 - indice * max(54 // max(len(elementos) - 1, 1), 8)
            texto = (
                f"<div class='texto'>{marcar(elemento['texto'])}</div>"
                if elemento.get("texto")
                else ""
            )
            degraus.append(
                f"<div class='elemento degrau {classe(indice, ativo)}' style='width:{largura}%'>"
                f"<div class='nome'>{marcar(elemento['titulo'])}</div>{texto}</div>"
            )
        return f"<div class='palco piramide'>{''.join(degraus)}</div>"

    if tipo == "fluxo":
        partes = []
        for indice, elemento in enumerate(elementos):
            if indice:
                partes.append("<div class='seta'>&#10140;</div>")
            partes.append(
                f"<div class='passo'>{cartao(elemento, classe(indice, ativo))}</div>"
            )
        return f"<div class='palco fluxo'>{''.join(partes)}</div>"

    if tipo == "lista":
        linhas = []
        for indice, elemento in enumerate(elementos):
            texto = (
                f"<div class='texto'>{marcar(elemento['texto'])}</div>"
                if elemento.get("texto")
                else ""
            )
            rotulo = elemento.get("rotulo") or str(indice + 1)
            linhas.append(
                f"<div class='elemento linha {classe(indice, ativo)}'>"
                f"<div class='numero'>{marcar(rotulo)}</div><div>"
                f"<div class='nome'>{marcar(elemento['titulo'])}</div>{texto}</div></div>"
            )
        return f"<div class='palco lista'>{''.join(linhas)}</div>"

    if tipo == "contraste":
        lados = "".join(
            f"<div class='lado'>{cartao(elemento, classe(indice, ativo))}</div>"
            for indice, elemento in enumerate(elementos)
        )
        return f"<div class='palco contraste'>{lados}</div>"

    if tipo == "chips":
        corpo = "".join(
            f"<div class='elemento chip {classe(indice, ativo)}'>{marcar(elemento['titulo'])}</div>"
            for indice, elemento in enumerate(elementos)
        )
        return f"<div class='palco chips'>{corpo}</div>"

    if tipo == "destaque":
        corpo = "".join(
            f"<div class='elemento {classe(indice, ativo)}'>"
            f"<div class='frase'>{marcar(elemento['titulo'])}</div>"
            f"<div class='apoio'>{marcar(elemento.get('texto', ''))}</div></div>"
            for indice, elemento in enumerate(elementos)
        )
        return f"<div class='palco destaque'>{corpo}</div>"

    if tipo == "tempo":
        marcos = []
        for indice, elemento in enumerate(elementos):
            marcos.append(
                f"<div class='elemento marco {classe(indice, ativo)}'>"
                f"<div class='quando'>{marcar(elemento.get('rotulo', ''))}</div>"
                f"<div class='nome'>{marcar(elemento['titulo'])}</div></div>"
            )
        return (
            "<div class='palco linha_do_tempo'><div class='trilho'>"
            f"{''.join(marcos)}</div></div>"
        )

    if tipo == "organograma":
        topo = cartao(elementos[0], classe(0, ativo))
        filhos = "".join(
            cartao(elemento, classe(indice + 1, ativo))
            for indice, elemento in enumerate(elementos[1:])
        )
        return (
            "<div class='palco organograma'>"
            f"<div class='topo'>{topo}</div><div class='tronco'></div>"
            f"<div class='filhos'>{filhos}</div></div>"
        )

    if tipo == "camadas":
        faixas = []
        for indice, elemento in enumerate(elementos):
            texto = (
                f"<div class='texto'>{marcar(elemento['texto'])}</div>"
                if elemento.get("texto")
                else ""
            )
            faixas.append(
                f"<div class='elemento faixa {classe(indice, ativo)}'>"
                f"<div class='nome'>{marcar(elemento['titulo'])}</div>{texto}</div>"
            )
        return f"<div class='palco camadas'>{''.join(faixas)}</div>"

    raise SystemExit(f"tipo de cena desconhecido: {tipo}")


def quadro(cena, cabecalho, ativo):
    if cena["tipo"] == "capa":
        return (
            "<section class='quadro capa'>"
            f"<div class='rotulo'>{marcar(cabecalho)}</div>"
            f"<div class='titulo'>{marcar(cena['titulo'])}</div>"
            f"<div class='nota'>{marcar(cena.get('nota', ''))}</div></section>"
        )
    rotulo = (
        f"<div class='rotulo'>{marcar(cena['rotulo'])}</div>" if cena.get("rotulo") else ""
    )
    return (
        "<section class='quadro'>"
        f"<div class='cabecalho'>{marcar(cabecalho)}</div>{rotulo}"
        f"<div class='titulo'>{marcar(cena['titulo'])}</div>"
        f"{palco(cena, ativo)}</section>"
    )


def pagina(corpo):
    return (
        "<!doctype html><html><head><meta charset='utf-8'>"
        f"<style>{ESTILO}</style></head><body>{corpo}</body></html>"
    )


def renderizar(cena, cabecalho, estados, pasta, prefixo):
    arquivos = []
    for lote in range(0, len(estados), POR_CAPTURA):
        fatia = estados[lote : lote + POR_CAPTURA]
        origem = pasta / f"{prefixo}_{lote:02d}.html"
        grande = pasta / f"{prefixo}_{lote:02d}.png"
        origem.write_text(
            pagina("".join(quadro(cena, cabecalho, ativo) for ativo in fatia)),
            encoding="utf-8",
        )
        subprocess.run(
            [
                CHROME,
                "--headless",
                "--disable-gpu",
                "--hide-scrollbars",
                f"--screenshot={grande}",
                f"--window-size={LARGURA},{ALTURA * len(fatia)}",
                str(origem),
            ],
            capture_output=True,
            check=True,
        )
        if not grande.exists():
            raise SystemExit(f"o Chrome não renderizou {prefixo}")
        for indice in range(len(fatia)):
            quadro_png = pasta / f"{prefixo}_{lote + indice:02d}_q.png"
            subprocess.run(
                [
                    "ffmpeg",
                    "-v",
                    "error",
                    "-i",
                    str(grande),
                    "-vf",
                    f"crop={LARGURA}:{ALTURA}:0:{indice * ALTURA}",
                    "-frames:v",
                    "1",
                    "-y",
                    str(quadro_png),
                ],
                check=True,
            )
            arquivos.append(quadro_png)
        grande.unlink()
    return arquivos


def montar(aula, pasta):
    pasta = pathlib.Path(pasta)
    if pasta.exists():
        shutil.rmtree(pasta)
    pasta.mkdir(parents=True)

    linha = linha_do_tempo.LinhaDoTempo(aula["roteiro"], aula["audio"], aula["nome"])
    quadros = []
    capitulos = []

    for indice, cena in enumerate(aula["cenas"]):
        inicio = linha.segundos(cena["marca"]) if cena.get("marca") else 0.0
        capitulos.append({"titulo": cena["titulo"], "segundos": round(inicio)})
        if cena["tipo"] == "capa":
            quadros.append((inicio, cena, -1, f"c{indice:02d}", 0))
            continue
        tempos = [linha.segundos(elemento["marca"]) for elemento in cena["elementos"]]
        estados = []
        for posicao, tempo in enumerate(tempos):
            estados.append((inicio if posicao == 0 else max(tempo, inicio), posicao))
        for ordem, (tempo, ativo) in enumerate(estados):
            quadros.append((tempo, cena, ativo, f"c{indice:02d}", ordem))

    quadros.sort(key=lambda item: item[0])
    for anterior, seguinte in zip(quadros, quadros[1:]):
        if seguinte[0] < anterior[0]:
            raise SystemExit("os quadros saíram fora de ordem")

    imagens = []
    por_cena = {}
    for tempo, cena, ativo, prefixo, ordem in quadros:
        por_cena.setdefault(prefixo, (cena, []))[1].append(ativo)
    renderizados = {}
    for prefixo, (cena, ativos) in por_cena.items():
        renderizados[prefixo] = renderizar(
            cena, aula["cabecalho"], ativos, pasta, prefixo
        )
    contadores = {}
    for tempo, cena, ativo, prefixo, ordem in quadros:
        posicao = contadores.get(prefixo, 0)
        contadores[prefixo] = posicao + 1
        imagens.append((tempo, renderizados[prefixo][posicao]))

    lista = pasta / "quadros.txt"
    linhas = []
    for posicao, (tempo, imagem) in enumerate(imagens):
        fim = imagens[posicao + 1][0] if posicao + 1 < len(imagens) else linha.duracao
        linhas.append(f"file '{imagem}'")
        linhas.append(f"duration {max(fim - tempo, 0.4):.3f}")
    linhas.append(f"file '{imagens[-1][1]}'")
    lista.write_text("\n".join(linhas) + "\n", encoding="utf-8")

    saida = pathlib.Path(aula["saida"])
    subprocess.run(
        [
            "ffmpeg",
            "-y",
            "-f",
            "concat",
            "-safe",
            "0",
            "-i",
            str(lista),
            "-i",
            str(aula["audio"]),
            "-c:v",
            "libx264",
            "-preset",
            "medium",
            "-crf",
            "23",
            "-pix_fmt",
            "yuv420p",
            "-r",
            "12",
            "-c:a",
            "aac",
            "-b:a",
            "128k",
            "-shortest",
            str(saida),
        ],
        capture_output=True,
        check=True,
    )
    print(
        f"{len(imagens)} quadros em {len(aula['cenas'])} cenas, "
        f"{saida.stat().st_size / 1048576:.1f} MB"
    )
    return capitulos


if __name__ == "__main__":
    descricao = json.loads(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"))
    montar(descricao, sys.argv[2])
