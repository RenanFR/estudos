import html
import json
import pathlib
import os
import shutil
import subprocess
import sys
import time

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import linha_do_tempo
import imagens
import pictogramas

CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
LARGURA, ALTURA = 1920, 1080
POR_CAPTURA = 8
QUADROS_POR_SEGUNDO = 15
PASSO = 1 / QUADROS_POR_SEGUNDO
AVANCOS = (0.25, 0.55, 0.8)
FOLGA_PARA_ANIMAR = 0.45
ESPERA_DO_CHROME = 240

ESTILO = """
* { box-sizing: border-box; }
html, body { margin: 0; padding: 0; background: #0D0F1A; }
body { font-family: -apple-system, 'Helvetica Neue', Arial, sans-serif; color: #EEF0F7; }
.quadro {
  width: 1920px; height: 1080px; padding: 72px 110px; --p: 1;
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

.futuro { opacity: 0.16; }
.passado { opacity: 0.5; }
.saindo { opacity: calc(1 - 0.5 * var(--p)); }
.elemento.ativo {
  opacity: calc(0.16 + 0.84 * var(--p));
  transform: translateY(calc((1 - var(--p)) * 22px)) scale(calc(0.968 + 0.032 * var(--p)));
}

.picto { width: 186px; height: 186px; color: #A897FF; flex: none; }
.ativo .picto { color: #CDBFFF; }
.ativo .picto * { stroke-dasharray: 1; stroke-dashoffset: calc(1 - var(--p)); }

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
.fluxo .flecha { width: 96px; height: 30px; color: #4A5178; flex: none; margin: 0 14px; }
.fluxo .flecha.desenhando { color: #7F6CF4; }
.fluxo .flecha.desenhando * { stroke-dasharray: 1; stroke-dashoffset: calc(1 - var(--p)); }

.lista { flex-direction: column; justify-content: center; gap: 22px; width: 100%; }
.lista .linha { display: flex; gap: 26px; align-items: flex-start; width: 100%; }
.lista .numero {
  min-width: 62px; height: 62px; border-radius: 16px; background: #1B2039; color: #A897FF;
  font-size: 30px; font-weight: 700; display: flex; align-items: center; justify-content: center; flex: none;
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

.palco.linha_do_tempo { align-items: center; }
.linha_do_tempo { width: 100%; }
.linha_do_tempo .trilho { display: flex; width: 100%; align-items: flex-start; position: relative; }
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
.linha_do_tempo .avanco {
  position: absolute; top: 18px; left: 0; height: 4px; background: #7F6CF4;
  width: calc(var(--avanco) * 100%);
}

.organograma { flex-direction: column; gap: 34px; align-items: center; width: 100%; }
.organograma .topo { width: 54%; }
.organograma .tronco { width: 4px; height: 44px; background: #232943; }
.organograma .filhos { display: flex; gap: 20px; width: 100%; position: relative; align-items: stretch; }
.organograma .filhos:before {
  content: ''; position: absolute; top: -24px; left: 8%; right: 8%; height: 4px; background: #232943;
}
.organograma .filhos > * { flex: 1; }

.palco.camadas { align-items: stretch; }
.camadas { flex-direction: column; gap: 18px; width: 100%; justify-content: center; }
.camadas .faixa {
  background: #161A2E; border: 2px solid #232943; border-left: 10px solid #39406A;
  border-radius: 14px; padding: 24px 34px;
}
.ativo.faixa {
  border-color: #7F6CF4; background: #1D2140;
  border-left-color: #7F6CF4; border-left-width: calc(10px + 14px * var(--p));
}
.camadas .nome { font-size: 38px; font-weight: 600; }
.camadas .texto { font-size: 27px; color: #B6BDD6; margin-top: 6px; }

.palco.vinheta { flex-direction: column; justify-content: center; gap: 34px; }
.vinheta .figuras { display: flex; gap: 28px; width: 100%; align-items: stretch; justify-content: center; }
.vinheta .figura {
  flex: 1; display: flex; flex-direction: column; align-items: center; text-align: center; gap: 14px;
  background: #161A2E; border: 2px solid #232943; border-radius: 24px; padding: 26px 22px; justify-content: flex-start;
}
.ativo.figura { border-color: #7F6CF4; background: #1D2140; box-shadow: 0 0 0 6px rgba(127,108,244,0.14); }
.figura .nome { font-size: 34px; font-weight: 700; line-height: 1.16; }
.figura .texto { font-size: 25px; color: #B6BDD6; line-height: 1.3; }
.vinheta .legenda { font-size: 40px; color: #FFD79A; font-weight: 700; text-align: center; line-height: 1.2; }

.palco.meme { align-items: stretch; }
.meme .linhas { display: flex; flex-direction: column; width: 100%; gap: 20px; justify-content: center; }
.meme .painel {
  display: flex; gap: 30px; align-items: center; flex: 1;
  background: #161A2E; border: 2px solid #232943; border-radius: 22px; padding: 20px 30px;
}
.ativo.painel { border-color: #7F6CF4; background: #1D2140; box-shadow: 0 0 0 6px rgba(127,108,244,0.14); }
.painel .reacao { display: flex; align-items: center; justify-content: center; flex: none; width: 190px; }
.painel .reacao .picto { width: 150px; height: 150px; }
.painel .dizeres { flex: 1; display: flex; flex-direction: column; gap: 8px; }
.painel .nome { font-size: 40px; font-weight: 700; line-height: 1.16; }
.painel .texto { font-size: 27px; color: #B6BDD6; line-height: 1.32; }
.painel.recusa .picto { color: #FF9D9D; }
.painel.aceita .picto { color: #9DE8B4; }

.meme.cerebro .painel .reacao .picto {
  width: calc(96px + var(--grau) * 22px); height: calc(96px + var(--grau) * 22px);
}
.meme.cerebro .ativo.painel .reacao { filter: drop-shadow(0 0 calc(6px + var(--grau) * 8px) rgba(168,151,255,0.65)); }

.palco.tudo_bem { gap: 44px; align-items: center; }
.tudo_bem .cena_fogo { position: relative; flex: none; width: 420px; display: flex; align-items: flex-end; justify-content: center; }
.tudo_bem .cena_fogo .picto { width: 300px; height: 300px; }
.tudo_bem .chamas { position: absolute; inset: 0; display: flex; align-items: flex-start; justify-content: space-between; }
.tudo_bem .chamas .picto { width: 110px; height: 110px; color: #FFB067; }
.tudo_bem .problemas { flex: 1; display: flex; flex-direction: column; gap: 18px; }
.tudo_bem .problema {
  background: #161A2E; border: 2px solid #232943; border-left: 8px solid #B2543F;
  border-radius: 14px; padding: 18px 28px; font-size: 32px; line-height: 1.26;
}
.ativo.problema { border-color: #7F6CF4; border-left-color: #FFB067; background: #1D2140; }
.tudo_bem .remate { font-size: 40px; color: #FFD79A; font-weight: 700; line-height: 1.2; }

.palco.dois_botoes { flex-direction: column; justify-content: center; gap: 34px; }
.dois_botoes .mesa { display: flex; gap: 34px; width: 100%; }
.dois_botoes .tecla {
  flex: 1; background: #161A2E; border: 2px solid #232943; border-radius: 24px;
  padding: 28px 32px; display: flex; flex-direction: column; gap: 12px; align-items: center; text-align: center;
}
.ativo.tecla { border-color: #7F6CF4; background: #1D2140; box-shadow: 0 0 0 6px rgba(127,108,244,0.14); }
.dois_botoes .tecla .picto { width: 120px; height: 120px; }
.dois_botoes .tecla .nome { font-size: 38px; font-weight: 700; line-height: 1.16; }
.dois_botoes .tecla .texto { font-size: 26px; color: #B6BDD6; line-height: 1.3; }
.dois_botoes .suor { display: flex; align-items: center; justify-content: center; gap: 30px; }
.dois_botoes .suor .picto { width: 200px; height: 200px; }
.dois_botoes .remate { font-size: 40px; color: #FFD79A; font-weight: 700; max-width: 900px; line-height: 1.2; }

.palco.rotulado { display: grid; grid-template-columns: 1fr 440px 1fr; gap: 34px; align-items: center; width: 100%; }
.rotulado .coluna { display: flex; flex-direction: column; gap: 24px; }
.rotulado .meio { display: flex; align-items: center; justify-content: center; }
.rotulado .meio .picto { width: 400px; height: 400px; }
.rotulado .etiqueta {
  background: #161A2E; border: 2px solid #232943; border-radius: 20px; padding: 22px 28px;
  display: flex; flex-direction: column; gap: 8px;
}
.ativo.etiqueta { border-color: #7F6CF4; background: #1D2140; box-shadow: 0 0 0 6px rgba(127,108,244,0.14); }
.rotulado .etiqueta .nome { font-size: 34px; font-weight: 700; line-height: 1.18; }
.rotulado .etiqueta .texto { font-size: 25px; color: #B6BDD6; line-height: 1.3; }

.palco.fala { align-items: center; gap: 46px; }
.fala .mascote { flex: none; }
.fala .mascote .picto { width: 310px; height: 310px; }
.fala .balao {
  flex: 1; background: #1D2140; border: 3px solid #7F6CF4; border-radius: 36px;
  padding: 40px 52px; position: relative; display: flex; flex-direction: column; gap: 24px;
}
.fala .balao:before {
  content: ''; position: absolute; left: -28px; top: 46%; width: 0; height: 0;
  border-top: 20px solid transparent; border-bottom: 20px solid transparent; border-right: 28px solid #7F6CF4;
}
.fala .frase { font-size: 52px; font-weight: 700; line-height: 1.18; }
.fala .apoio { font-size: 30px; color: #B6BDD6; line-height: 1.3; margin-top: 10px; }

.palco.placa { flex-direction: column; justify-content: center; align-items: center; gap: 30px; }
.placa .sinal { display: flex; align-items: center; justify-content: center; }
.sinal:empty, .mascote:empty, .meio:empty, .reacao:empty { display: none; }
.placa .sinal .picto {
  width: calc(290px - var(--itens) * 26px); height: calc(290px - var(--itens) * 26px); color: #FFD79A;
}
.placa .avisos {
  display: flex; flex-direction: column; width: 100%;
  gap: calc(26px - var(--itens) * 2px);
}
.placa .aviso {
  background: #1C1726; border: 2px solid #4A3A1E; border-left: 10px solid #FFD79A;
  border-radius: 16px; padding: calc(28px - var(--itens) * 2px) 30px;
}
.ativo.aviso { border-color: #FFD79A; background: #2A2010; }
.placa .aviso .nome {
  font-size: calc(44px - var(--itens) * 2px); font-weight: 700; line-height: 1.2;
}
.placa .aviso .texto {
  font-size: calc(32px - var(--itens) * 1.5px); color: #CBBFA6; margin-top: 6px; line-height: 1.3;
}

.capa { justify-content: center; }
.capa .titulo {
  font-size: 118px;
  opacity: calc(0.12 + 0.88 * var(--p));
  transform: translateY(calc((1 - var(--p)) * 28px));
}
.capa .nota {
  font-size: 36px; color: #8E97B8; margin-top: 34px;
  opacity: calc(0.05 + 0.95 * var(--p));
}
strong { color: #C7B8FF; font-weight: 700; }
em { font-style: normal; color: #FFD79A; font-weight: 700; }

.imagem_real {
  width: 400px; height: 280px; object-fit: contain; border-radius: 14px;
  border: none; background: transparent;
}
.painel .reacao .imagem_real { width: 340px; height: 215px; }
.meme.cerebro .painel .reacao .imagem_real {
  width: calc(236px + var(--grau) * 30px); height: calc(148px + var(--grau) * 20px);
}
.tudo_bem .cena_fogo:has(.imagem_real) { width: 660px; }
.tudo_bem .cena_fogo .imagem_real { width: 640px; height: 560px; }
.dois_botoes .tecla .imagem_real { width: 330px; height: 225px; }
.palco.rotulado:has(.imagem_real) { grid-template-columns: 1fr 580px 1fr; }
.rotulado .meio .imagem_real { width: 568px; height: 580px; }
.fala .mascote .imagem_real { width: 600px; height: 620px; }
.vinheta .figura .imagem_real { width: 340px; height: 235px; }
.placa .sinal .imagem_real {
  width: calc(880px - var(--itens) * 55px); height: calc(540px - var(--itens) * 42px);
}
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
    if indice == ativo - 1:
        return "saindo"
    return "passado" if indice < ativo else "futuro"


def nome_e_texto(elemento, tamanho_do_nome="nome"):
    texto = (
        f"<div class='texto'>{marcar(elemento['texto'])}</div>"
        if elemento.get("texto")
        else ""
    )
    return f"<div class='{tamanho_do_nome}'>{marcar(elemento['titulo'])}</div>{texto}"


def cartao(elemento, estado, extra=""):
    marca = (
        f"<div class='marca'>{marcar(elemento['rotulo'])}</div>"
        if elemento.get("rotulo")
        else ""
    )
    return (
        f"<div class='elemento cartao {estado} {extra}'>{marca}"
        f"{nome_e_texto(elemento)}</div>"
    )


def flecha(desenhando):
    return (
        f"<svg class='flecha {desenhando}' viewBox='0 0 96 30' fill='none' "
        "stroke='currentColor' stroke-width='4' stroke-linecap='round' "
        "stroke-linejoin='round'><path pathLength='1' d='M6 15 H74'/>"
        "<path pathLength='1' d='M64 6 L76 15 L64 24'/></svg>"
    )


def palco(cena, ativo, avanco):
    tipo = cena["tipo"]
    elementos = cena.get("elementos", [])
    total = max(len(elementos), 1)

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
                partes.append(flecha("desenhando" if indice == ativo else ""))
            partes.append(
                f"<div class='passo'>{cartao(elemento, classe(indice, ativo))}</div>"
            )
        return f"<div class='palco fluxo'>{''.join(partes)}</div>"

    if tipo == "lista":
        linhas = []
        for indice, elemento in enumerate(elementos):
            rotulo = elemento.get("rotulo") or str(indice + 1)
            linhas.append(
                f"<div class='elemento linha {classe(indice, ativo)}'>"
                f"<div class='numero'>{marcar(rotulo)}</div><div>"
                f"{nome_e_texto(elemento)}</div></div>"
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
        preenchido = min(max((ativo + avanco - 0.5) / total, 0.0), 1.0)
        return (
            "<div class='palco linha_do_tempo'><div class='trilho'>"
            f"{''.join(marcos)}"
            f"<div class='avanco' style='--avanco:{preenchido:.4f}'></div>"
            "</div></div>"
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
            faixas.append(
                f"<div class='elemento faixa {classe(indice, ativo)}'>"
                f"{nome_e_texto(elemento)}</div>"
            )
        return f"<div class='palco camadas'>{''.join(faixas)}</div>"

    if tipo == "vinheta":
        figuras = []
        for indice, elemento in enumerate(elementos):
            estado = classe(indice, ativo)
            figuras.append(
                f"<div class='elemento figura {estado}'>"
                f"{arte(elemento)}"
                f"{nome_e_texto(elemento)}</div>"
            )
        legenda = (
            f"<div class='legenda'>{marcar(cena['legenda'])}</div>"
            if cena.get("legenda")
            else ""
        )
        return (
            "<div class='palco vinheta'>"
            f"<div class='figuras'>{''.join(figuras)}</div>{legenda}</div>"
        )

    if tipo == "meme":
        formato = cena.get("formato", "recusa_aceita")

        if formato in ("recusa_aceita", "cerebro"):
            paineis = []
            for indice, elemento in enumerate(elementos):
                reacao = elemento.get("reacao", "")
                paineis.append(
                    f"<div class='elemento painel {reacao} {classe(indice, ativo)}' "
                    f"style='--grau:{indice}'>"
                    f"<div class='reacao'>{arte(elemento)}</div>"
                    f"<div class='dizeres'>{nome_e_texto(elemento)}</div></div>"
                )
            return (
                f"<div class='palco meme {formato}'>"
                f"<div class='linhas'>{''.join(paineis)}</div></div>"
            )

        if formato == "tudo_bem":
            problemas = [e for e in elementos if not e.get("remate")]
            remates = [e for e in elementos if e.get("remate")]
            chamas = "".join(
                pictogramas.desenho("fogo") for _ in range(min(len(problemas), 4))
            )
            linhas = []
            for indice, elemento in enumerate(elementos):
                if elemento.get("remate"):
                    linhas.append(
                        f"<div class='elemento remate {classe(indice, ativo)}'>"
                        f"{marcar(elemento['titulo'])}</div>"
                    )
                else:
                    linhas.append(
                        f"<div class='elemento problema {classe(indice, ativo)}'>"
                        f"{marcar(elemento['titulo'])}</div>"
                    )
            return (
                "<div class='palco tudo_bem'>"
                f"<div class='cena_fogo'><div class='chamas'>{chamas}</div>"
                f"{arte(cena)}</div>"
                f"<div class='problemas'>{''.join(linhas)}</div></div>"
            )

        if formato == "dois_botoes":
            teclas = []
            remate = ""
            for indice, elemento in enumerate(elementos[:2]):
                teclas.append(
                    f"<div class='elemento tecla {classe(indice, ativo)}'>"
                    f"{arte(elemento)}"
                    f"{nome_e_texto(elemento)}</div>"
                )
            if len(elementos) > 2:
                remate = (
                    f"<div class='elemento remate {classe(2, ativo)}'>"
                    f"{marcar(elementos[2]['titulo'])}</div>"
                )
            return (
                "<div class='palco dois_botoes'>"
                f"<div class='mesa'>{''.join(teclas)}</div>"
                f"<div class='suor'>{pictogramas.desenho('pessoa_suando')}{remate}</div>"
                "</div>"
            )

        raise SystemExit(f"formato de meme desconhecido: {formato}")

    if tipo == "rotulado":
        metade = (len(elementos) + 1) // 2
        colunas = []
        for lado in (elementos[:metade], elementos[metade:]):
            etiquetas = []
            for elemento in lado:
                indice = elementos.index(elemento)
                etiquetas.append(
                    f"<div class='elemento etiqueta {classe(indice, ativo)}'>"
                    f"{nome_e_texto(elemento)}</div>"
                )
            colunas.append(f"<div class='coluna'>{''.join(etiquetas)}</div>")
        return (
            "<div class='palco rotulado'>"
            f"{colunas[0]}"
            f"<div class='meio'>{arte(cena, 'ativo')}</div>"
            f"{colunas[1]}</div>"
        )

    if tipo == "fala":
        falas = []
        for indice, elemento in enumerate(elementos):
            apoio = (
                f"<div class='apoio'>{marcar(elemento['texto'])}</div>"
                if elemento.get("texto")
                else ""
            )
            falas.append(
                f"<div class='elemento {classe(indice, ativo)}'>"
                f"<div class='frase'>{marcar(elemento['titulo'])}</div>{apoio}</div>"
            )
        return (
            "<div class='palco fala'>"
            f"<div class='mascote ativo'>{arte(cena)}</div>"
            f"<div class='balao'>{''.join(falas)}</div></div>"
        )

    if tipo == "placa":
        avisos = []
        for indice, elemento in enumerate(elementos):
            avisos.append(
                f"<div class='elemento aviso {classe(indice, ativo)}'>"
                f"{nome_e_texto(elemento)}</div>"
            )
        return (
            f"<div class='palco placa' style='--itens:{len(elementos)}'>"
            f"<div class='sinal ativo'>{arte(cena)}</div>"
            f"<div class='avisos'>{''.join(avisos)}</div></div>"
        )

    raise SystemExit(f"tipo de cena desconhecido: {tipo}")


def quadro(cena, cabecalho, ativo, avanco):
    estilo = f"--p:{avanco:.3f}"
    if cena["tipo"] == "capa":
        return (
            f"<section class='quadro capa' style='{estilo}'>"
            f"<div class='rotulo'>{marcar(cabecalho)}</div>"
            f"<div class='titulo'>{marcar(cena['titulo'])}</div>"
            f"<div class='nota'>{marcar(cena.get('nota', ''))}</div></section>"
        )
    rotulo = (
        f"<div class='rotulo'>{marcar(cena['rotulo'])}</div>" if cena.get("rotulo") else ""
    )
    return (
        f"<section class='quadro' style='{estilo}'>"
        f"<div class='cabecalho'>{marcar(cabecalho)}</div>{rotulo}"
        f"<div class='titulo'>{marcar(cena['titulo'])}</div>"
        f"{palco(cena, ativo, avanco)}</section>"
    )


def capturar(origem, grande, quantos, pasta, prefixo):
    perfil = pasta / f"perfil_{os.getpid()}"
    for tentativa in range(1, 4):
        try:
            subprocess.run(
                [
                    CHROME,
                    "--headless",
                    "--disable-gpu",
                    "--allow-file-access-from-files",
                    "--hide-scrollbars",
                    f"--user-data-dir={perfil}",
                    f"--screenshot={grande}",
                    f"--window-size={LARGURA},{ALTURA * quantos}",
                    str(origem),
                ],
                capture_output=True,
                timeout=ESPERA_DO_CHROME,
            )
        except subprocess.TimeoutExpired:
            print(f"o Chrome travou em {prefixo}, tentativa {tentativa} de 3")
        if grande.exists():
            return
        print(f"o Chrome falhou em {prefixo}, tentativa {tentativa} de 3")
        time.sleep(4 * tentativa)
    raise SystemExit(f"o Chrome não renderizou {prefixo} em três tentativas")


def arte(fonte, classes=""):
    chave = fonte.get("imagem")
    if chave:
        return imagens.marcacao(chave, classes)
    desenho = fonte.get("desenho")
    if desenho:
        return pictogramas.desenho(desenho, classes)
    return ""


def renderizar(cena, cabecalho, estados, pasta, prefixo):
    arquivos = []
    for lote in range(0, len(estados), POR_CAPTURA):
        fatia = estados[lote : lote + POR_CAPTURA]
        origem = pasta / f"{prefixo}_{lote:03d}.html"
        grande = pasta / f"{prefixo}_{lote:03d}.png"
        corpo = "".join(
            quadro(cena, cabecalho, ativo, avanco) for ativo, avanco in fatia
        )
        origem.write_text(
            "<!doctype html><html><head><meta charset='utf-8'>"
            f"<style>{ESTILO}</style></head><body>{corpo}</body></html>",
            encoding="utf-8",
        )
        capturar(origem, grande, len(fatia), pasta, prefixo)
        for indice in range(len(fatia)):
            quadro_png = pasta / f"{prefixo}_{lote + indice:03d}_q.png"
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
        origem.unlink()
    return arquivos


def instante(linha, item):
    if item.get("segundos") is not None:
        return float(item["segundos"])
    return linha.segundos(item["marca"]) if item.get("marca") else 0.0


def marcos_da_aula(aula, linha):
    quadros = []
    capitulos = []
    for indice, cena in enumerate(aula["cenas"]):
        inicio = instante(linha, cena)
        capitulos.append({"titulo": cena["titulo"], "segundos": round(inicio)})
        prefixo = f"c{indice:03d}"
        if cena["tipo"] == "capa":
            quadros.append((inicio, cena, -1, prefixo))
            continue
        for posicao, elemento in enumerate(cena["elementos"]):
            tempo = instante(linha, elemento)
            quadros.append((inicio if posicao == 0 else max(tempo, inicio), cena, posicao, prefixo))
    quadros.sort(key=lambda item: item[0])
    return quadros, capitulos


def com_movimento(quadros, duracao):
    expandido = []
    for posicao, (tempo, cena, ativo, prefixo) in enumerate(quadros):
        seguinte = quadros[posicao + 1][0] if posicao + 1 < len(quadros) else duracao
        if seguinte - tempo >= FOLGA_PARA_ANIMAR and cena.get("movimento", True):
            for ordem, avanco in enumerate(AVANCOS):
                expandido.append((tempo + ordem * PASSO, cena, ativo, prefixo, avanco))
            expandido.append((tempo + len(AVANCOS) * PASSO, cena, ativo, prefixo, 1.0))
        else:
            expandido.append((tempo, cena, ativo, prefixo, 1.0))
    return expandido


def montar(aula, pasta):
    pasta = pathlib.Path(pasta)
    if pasta.exists():
        shutil.rmtree(pasta)
    pasta.mkdir(parents=True)

    linha = linha_do_tempo.LinhaDoTempo(aula["roteiro"], aula["audio"], aula["nome"])
    quadros, capitulos = marcos_da_aula(aula, linha)
    for anterior, seguinte in zip(quadros, quadros[1:]):
        if seguinte[0] < anterior[0]:
            raise SystemExit("os quadros saíram fora de ordem")
    quadros = com_movimento(quadros, linha.duracao)

    por_cena = {}
    for tempo, cena, ativo, prefixo, avanco in quadros:
        por_cena.setdefault(prefixo, (cena, []))[1].append((ativo, avanco))
    (pasta / "cenas_esperadas.txt").write_text(str(len(por_cena)), encoding="utf-8")
    renderizados = {}
    for prefixo, (cena, estados) in por_cena.items():
        renderizados[prefixo] = renderizar(
            cena, aula["cabecalho"], estados, pasta, prefixo
        )

    imagens = []
    contadores = {}
    for tempo, cena, ativo, prefixo, avanco in quadros:
        posicao = contadores.get(prefixo, 0)
        contadores[prefixo] = posicao + 1
        imagens.append((tempo, renderizados[prefixo][posicao]))

    lista = pasta / "quadros.txt"
    linhas = []
    for posicao, (tempo, imagem) in enumerate(imagens):
        fim = imagens[posicao + 1][0] if posicao + 1 < len(imagens) else linha.duracao
        linhas.append(f"file '{imagem}'")
        linhas.append(f"duration {max(fim - tempo, PASSO):.4f}")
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
            str(QUADROS_POR_SEGUNDO),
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
