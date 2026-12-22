import html, pathlib, subprocess, sys

CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
SAIDA = pathlib.Path.home() / "Documents/Carreira/Estudo-TRF3/COLANTE-TRF3.pdf"

ESTILO = """
@page { size: A4 portrait; margin: 7mm 7mm 9mm 7mm; }
* { box-sizing: border-box; margin: 0; padding: 0; }
body { font-family: "Helvetica Neue", Arial, sans-serif; font-size: 8.3pt; line-height: 1.26;
       color: #111; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
.pagina { page-break-after: always; }
.pagina:last-child { page-break-after: auto; }
.topo { display: flex; align-items: baseline; justify-content: space-between;
        border-bottom: 1.6pt solid #111; padding-bottom: 1.5mm; margin-bottom: 2.5mm; }
.topo h1 { font-size: 13pt; letter-spacing: -0.2pt; }
.topo .pag { font-size: 7.4pt; color: #666; letter-spacing: 0.6pt; text-transform: uppercase; }
.colunas { column-count: 3; column-gap: 4mm; column-fill: auto; }
.colunas.duas { column-count: 2; column-gap: 5mm; }
.grupo { margin-bottom: 2.6mm; }
.grupo > h2 { break-after: avoid; }
.grupo > h2 { font-size: 8.6pt; background: #111; color: #fff; padding: 0.7mm 1.4mm;
              display: flex; justify-content: space-between; align-items: baseline; gap: 1mm; }
.grupo > h2 > span:first-child { min-width: 0; }
.grupo > h2 .aula { font-size: 6.4pt; font-weight: 400; opacity: .72; letter-spacing: .4pt;
                    flex: 0 0 auto; white-space: nowrap; padding-left: 1.6mm; }
.linha { display: flex; gap: 1.6mm; padding: 0.55mm 1.4mm; border-bottom: 0.3pt solid #d8d8d8;
         break-inside: avoid; }
.linha:last-child { border-bottom: none; }
.linha .ch { flex: 0 0 23%; font-weight: 700; }
.linha .vl { flex: 1 1 auto; }
.larga .ch { flex: 0 0 34%; }
.estreita .ch { flex: 0 0 15%; }
.solta { display: block; padding: 0.55mm 1.4mm; border-bottom: 0.3pt solid #d8d8d8; break-inside: avoid; }
.solta:last-child { border-bottom: none; }
b, strong { font-weight: 700; }
.n { font-variant-numeric: tabular-nums; font-weight: 700; }
.q { color: #444; font-style: italic; }
.enun { font-style: italic; color: #333; }
.enun::before { content: "\201C"; }
.enun::after { content: "\201D"; }
.abre { display: block; padding-left: 2.4mm; }
.arvore { padding: 1mm 1.4mm; }
.arvore .raiz { font-weight: 700; }
.arvore .ramo { display: flex; gap: 1.4mm; padding-left: 2.6mm; position: relative; }
.arvore .ramo::before { content: ""; position: absolute; left: 0.7mm; top: 0; bottom: 0;
                        border-left: 0.4pt solid #999; }
.arvore .ramo .rot { flex: 0 0 30%; font-weight: 700; }
.alerta { background: #eee; border-left: 1.6pt solid #111; padding: 0.8mm 1.4mm; margin-top: 0.6mm; }
.rodape { position: fixed; bottom: 2mm; left: 7mm; right: 7mm; font-size: 6.2pt; color: #888;
          display: flex; justify-content: space-between; border-top: 0.3pt solid #ccc; padding-top: 0.7mm; }
"""

def esc(t):
    t = html.escape(str(t))
    while "**" in t:
        t = t.replace("**", "<b>", 1).replace("**", "</b>", 1)
    while "//" in t:
        t = t.replace("//", '<span class="q">', 1).replace("//", "</span>", 1)
    return t.replace("*", "")

def montar(paginas):
    saida = [f"<!DOCTYPE html><html lang=pt-BR><head><meta charset=utf-8>"
             f"<title>Colante TRF3</title><style>{ESTILO}</style></head><body>"]
    for pag in paginas:
        cls = "colunas duas" if pag.get("duas") else "colunas"
        saida.append(f'<section class="pagina"><div class="topo"><h1>{esc(pag["titulo"])}</h1>'
                     f'<span class="pag">{esc(pag["chapeu"])}</span></div>'
                     f'<div class="{cls}">')
        for grupo in pag["grupos"]:
            saida.append('<div class="grupo">')
            saida.append(f'<h2><span>{esc(grupo["titulo"])}</span>'
                         f'<span class="aula">{esc(grupo.get("aula",""))}</span></h2>')
            estilo_linha = grupo.get("largura", "")
            for item in grupo["linhas"]:
                if isinstance(item, tuple):
                    if estilo_linha == "gatilho":
                        saida.append(f'<div class="solta"><span class="enun">{esc(item[0])}</span>'
                                     f'<span class="abre">{esc(item[1])}</span></div>')
                    elif estilo_linha == "larga":
                        saida.append(f'<div class="solta"><b>{esc(item[0])}</b> {esc(item[1])}</div>')
                    else:
                        saida.append(f'<div class="linha {estilo_linha}"><span class="ch">{esc(item[0])}</span>'
                                     f'<span class="vl">{esc(item[1])}</span></div>')
                elif isinstance(item, dict):
                    saida.append('<div class="arvore">')
                    saida.append(f'<div class="raiz">{esc(item["raiz"])}</div>')
                    for rot, val in item["ramos"]:
                        saida.append(f'<div class="ramo"><span class="rot">{esc(rot)}</span>'
                                     f'<span>{esc(val)}</span></div>')
                    saida.append("</div>")
                elif item.startswith("!"):
                    saida.append(f'<div class="alerta">{esc(item[1:])}</div>')
                else:
                    saida.append(f'<div class="solta">{esc(item)}</div>')
            saida.append("</div>")
        saida.append("</div></section>")
    saida.append("</body></html>")
    return "\n".join(saida)

def gerar(paginas, destino=SAIDA):
    fonte = pathlib.Path("/private/tmp/claude-501/s/752776957142/scratchpad/colante.html")
    fonte.write_text(montar(paginas), encoding="utf-8")
    destino.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run([CHROME, "--headless", "--disable-gpu", "--no-pdf-header-footer",
                    f"--print-to-pdf={destino}", fonte.as_uri()],
                   check=True, capture_output=True, timeout=180)
    return destino
