import pathlib

FUNDO = "#161A2B"
FUNDO_ALTO = "#1E2338"
BORDA = "#2A3049"
TEXTO = "#EEF0F7"
TEXTO_FRACO = "#9AA2BD"
ROXO = "#7F6CF4"
ROXO_CLARO = "#A897FF"
ROXO_FUNDO = "#1D1A33"
VERDE = "#27C07A"
AMBAR = "#F0A818"
VERMELHO = "#E8585F"

FONTE = "-apple-system, 'Helvetica Neue', Arial, sans-serif"
SAIDA = pathlib.Path(__file__).resolve().parent.parent / "assets" / "diagramas"


def escapar(texto):
    return (
        texto.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
    )


def rotulo(x, y, texto, tamanho=13, cor=TEXTO, peso="400", ancora="start"):
    return (
        f'<text x="{x}" y="{y}" font-family="{FONTE}" font-size="{tamanho}" '
        f'fill="{cor}" font-weight="{peso}" text-anchor="{ancora}">{escapar(texto)}</text>'
    )


def caixa(x, y, largura, altura, fundo=FUNDO_ALTO, borda=BORDA, raio=10):
    return (
        f'<rect x="{x}" y="{y}" width="{largura}" height="{altura}" rx="{raio}" '
        f'fill="{fundo}" stroke="{borda}" stroke-width="1.5"/>'
    )


def caixa_com_texto(
    x,
    y,
    largura,
    altura,
    titulo,
    linhas=(),
    fundo=FUNDO_ALTO,
    borda=BORDA,
    cor_do_titulo=TEXTO,
):
    partes = [caixa(x, y, largura, altura, fundo, borda)]
    meio = x + largura / 2
    bloco = 14 + len(linhas) * 17
    topo = y + (altura - bloco) / 2 + 13
    partes.append(
        rotulo(meio, topo, titulo, 14, cor_do_titulo, "600", "middle")
    )
    for indice, linha in enumerate(linhas):
        partes.append(
            rotulo(meio, topo + 19 + indice * 17, linha, 12, TEXTO_FRACO, "400", "middle")
        )
    return "".join(partes)


def seta(x1, y1, x2, y2, cor=TEXTO_FRACO, tracejada=False):
    traco = ' stroke-dasharray="5 4"' if tracejada else ""
    return (
        f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{cor}" '
        f'stroke-width="1.6"{traco} marker-end="url(#ponta)"/>'
    )


def documento(largura, altura, corpo, titulo, legenda=None):
    marcador = (
        '<defs><marker id="ponta" viewBox="0 0 10 10" refX="9" refY="5" '
        'markerWidth="6" markerHeight="6" orient="auto-start-reverse">'
        f'<path d="M 0 0 L 10 5 L 0 10 z" fill="{TEXTO_FRACO}"/></marker></defs>'
    )
    cabecalho = rotulo(24, 34, titulo, 17, TEXTO, "700")
    rodape = (
        rotulo(24, altura - 16, legenda, 11, TEXTO_FRACO) if legenda else ""
    )
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {largura} {altura}" '
        f'width="{largura}" height="{altura}">'
        f'{marcador}<rect width="{largura}" height="{altura}" rx="14" fill="{FUNDO}"/>'
        f"{cabecalho}{corpo}{rodape}</svg>"
    )


def gravar(nome, conteudo):
    caminho = SAIDA / nome
    caminho.write_text(conteudo, encoding="utf-8")
    print(f"{nome}: {len(conteudo)} bytes")


def cobit():
    corpo = [
        rotulo(24, 56, "Governança", 12, ROXO_CLARO, "600"),
        caixa_com_texto(
            24,
            68,
            200,
            96,
            "EDM",
            ("Evaluate, Direct", "and Monitor", "5 objetivos"),
            ROXO_FUNDO,
            ROXO,
            ROXO_CLARO,
        ),
        rotulo(252, 56, "Gestão", 12, TEXTO_FRACO, "600"),
    ]
    nomes = [
        ("APO", "Align, Plan", "and Organise", "14"),
        ("BAI", "Build, Acquire", "and Implement", "11"),
        ("DSS", "Deliver, Service", "and Support", "6"),
        ("MEA", "Monitor, Evaluate", "and Assess", "4"),
    ]
    for indice, (sigla, um, dois, quantidade) in enumerate(nomes):
        x = 252 + indice * 112
        corpo.append(
            caixa_com_texto(
                x, 68, 100, 96, sigla, (um, dois, f"{quantidade} objetivos")
            )
        )
    corpo.append(
        rotulo(
            24,
            200,
            "5 + 14 + 11 + 6 + 4 = 40 objetivos de governança e gestão",
            14,
            TEXTO,
            "600",
        )
    )
    corpo.append(
        rotulo(
            24,
            224,
            "A separação entre governança e gestão é o coração do modelo: só o EDM governa.",
            12,
            TEXTO_FRACO,
        )
    )
    return documento(
        720,
        252,
        "".join(corpo),
        "COBIT 2019, os cinco domínios",
    )


def itil():
    corpo = [
        caixa_com_texto(
            24, 112, 126, 76, "Oportunidade", ("e demanda",), ROXO_FUNDO, ROXO, ROXO_CLARO
        ),
        seta(156, 150, 188, 150),
        caixa(194, 56, 376, 188, FUNDO_ALTO, ROXO),
        rotulo(382, 80, "Cadeia de valor de serviço", 12, ROXO_CLARO, "600", "middle"),
        caixa_com_texto(206, 94, 108, 52, "Engajar", ("a porta",), FUNDO, VERDE),
        caixa_com_texto(322, 94, 118, 52, "Desenhar e", ("fazer a transição",), FUNDO),
        caixa_com_texto(448, 94, 110, 52, "Obter", ("e construir",), FUNDO),
        caixa_com_texto(206, 156, 352, 36, "Entregar e suportar", (), FUNDO),
        caixa_com_texto(206, 200, 172, 32, "Planejar", (), FUNDO, AMBAR),
        caixa_com_texto(386, 200, 172, 32, "Melhorar", (), FUNDO, AMBAR),
        seta(576, 150, 608, 150),
        caixa_com_texto(
            614, 112, 82, 76, "Valor", (), ROXO_FUNDO, ROXO, ROXO_CLARO
        ),
        rotulo(
            24,
            276,
            "Planejar e melhorar são transversais, não etapas: quem desenha a cadeia em fila errou o conceito.",
            12,
            AMBAR,
        ),
        rotulo(
            24,
            300,
            "SVS: princípios orientadores, governança, cadeia de valor, práticas e melhoria contínua.",
            12,
            TEXTO_FRACO,
        ),
        rotulo(
            24,
            322,
            "34 práticas: 14 gerais, 17 de gerenciamento de serviço, 3 técnicas. 4 dimensões cercam tudo.",
            12,
            TEXTO_FRACO,
        ),
    ]
    return documento(
        720, 346, "".join(corpo), "ITIL 4, o Sistema de Valor de Serviço"
    )


def custodia():
    alineas = [
        ("a)", "Mídias", "dos dispositivos afetados", "ou as imagens forenses"),
        ("b)", "Dados voláteis", "nos dispositivos,", "como a memória RAM"),
        ("c)", "Registros", "todos os eventos", "citados no documento"),
    ]
    corpo = [rotulo(24, 58, "A ETIR coleta e preserva", 12, ROXO_CLARO, "600")]
    for indice, (letra, titulo, um, dois) in enumerate(alineas):
        x = 24 + indice * 228
        corpo.append(caixa_com_texto(x, 70, 212, 100, titulo, (um, dois)))
        corpo.append(rotulo(x + 12, 90, letra, 11, TEXTO_FRACO, "700"))
    corpo.append(
        rotulo(
            24,
            196,
            "Desligar a máquina para preservar a prova destrói a parte dela que só existe com a máquina ligada.",
            12,
            AMBAR,
        )
    )
    corpo.append(rotulo(24, 234, "E como se prova que nada foi trocado", 12, ROXO_CLARO, "600"))
    passos = [
        ("Lista de hashes", "de tudo que foi coletado"),
        ("Hash da lista", "gerado sobre o próprio arquivo"),
        ("Lacre e custódia", "Termo de Custódia, pela ETIR"),
    ]
    for indice, (titulo, nota) in enumerate(passos):
        x = 24 + indice * 228
        corpo.append(caixa_com_texto(x, 246, 212, 68, titulo, (nota,)))
        if indice < 2:
            corpo.append(seta(x + 214, 280, x + 226, 280))
    corpo.append(
        rotulo(
            24,
            344,
            "Se o serviço precisa voltar e a mídia não dá para preservar, copia-se mantendo diretórios e metadados,",
            12,
            TEXTO_FRACO,
        )
    )
    corpo.append(
        rotulo(
            24,
            364,
            "e a impossibilidade vai registrada em relatório. Hora Legal Brasileira do Observatório Nacional.",
            12,
            TEXTO_FRACO,
        )
    )
    corpo.append(
        rotulo(
            24,
            384,
            "Logs guardados por no mínimo 6 meses. Comunicação imediata à polícia judiciária e ao Ministério Público.",
            12,
            TEXTO_FRACO,
        )
    )
    return documento(
        720, 408, "".join(corpo), "Portaria 162, o que se coleta no incidente"
    )


def planejamento():
    corpo = [
        caixa_com_texto(
            24, 64, 300, 54, "PEI", ("o que o órgão quer ser, não é de TI",), ROXO_FUNDO, ROXO, ROXO_CLARO
        ),
        seta(174, 122, 174, 138),
        caixa_com_texto(
            24, 142, 300, 54, "PETI", ("o rumo da tecnologia, 4 a 5 anos",)
        ),
        seta(174, 200, 174, 216),
        caixa_com_texto(
            24, 220, 300, 54, "PDTI", ("ações, projetos e orçamento, 2 anos",)
        ),
        rotulo(24, 300, "Derivação sempre de cima para baixo.", 12, TEXTO_FRACO),
        rotulo(
            24, 318, "PDTI sem PETI é lista de desejo da TI.", 12, TEXTO_FRACO
        ),
        rotulo(372, 56, "BSC, a ordem da causa", 12, TEXTO_FRACO, "600"),
    ]
    perspectivas = [
        ("Financeiro", TEXTO_FRACO),
        ("Cliente", TEXTO_FRACO),
        ("Processos internos", TEXTO_FRACO),
        ("Aprendizado e crescimento", TEXTO_FRACO),
    ]
    for indice, (nome, cor) in enumerate(perspectivas):
        y = 68 + indice * 50
        corpo.append(caixa_com_texto(372, y, 324, 40, nome, (), FUNDO_ALTO, BORDA))
        if indice < 3:
            corpo.append(seta(534, y + 46, 534, y + 36, TEXTO_FRACO))
    corpo.append(
        rotulo(
            372,
            300,
            "No setor público a pirâmide inverte: o cidadão",
            12,
            AMBAR,
        )
    )
    corpo.append(
        rotulo(372, 318, "sobe ao topo e o financeiro desce.", 12, AMBAR)
    )
    return documento(
        720, 342, "".join(corpo), "A pilha de planos e o BSC"
    )


def lgpd():
    corpo = [
        caixa_com_texto(
            24, 76, 150, 72, "Titular", ("a pessoa natural",), FUNDO_ALTO, BORDA
        ),
        seta(180, 112, 216, 112),
        caixa_com_texto(
            222,
            76,
            180,
            72,
            "Controlador",
            ("decide sobre", "o tratamento"),
            ROXO_FUNDO,
            ROXO,
            ROXO_CLARO,
        ),
        seta(408, 112, 444, 112),
        caixa_com_texto(
            450,
            76,
            180,
            72,
            "Operador",
            ("trata em nome", "do controlador"),
        ),
        caixa_com_texto(
            222,
            176,
            180,
            64,
            "Encarregado",
            ("canal, não decisor",),
            FUNDO_ALTO,
            VERDE,
        ),
        seta(312, 172, 312, 152, TEXTO_FRACO, True),
        seta(99, 160, 230, 192, TEXTO_FRACO, True),
        seta(408, 208, 444, 208, TEXTO_FRACO, True),
        caixa_com_texto(450, 184, 120, 48, "ANPD", (), FUNDO_ALTO, BORDA),
        rotulo(
            24,
            276,
            "A responsabilidade pelo tratamento continua do controlador. No poder público a indicação do",
            12,
            TEXTO_FRACO,
        ),
        rotulo(
            24,
            296,
            "encarregado é obrigatória e o ato tem que ser publicado.",
            12,
            TEXTO_FRACO,
        ),
        rotulo(
            24,
            326,
            "As multas dos incisos II e III do artigo 52 não alcançam o órgão público.",
            12,
            AMBAR,
        ),
    ]
    return documento(720, 350, "".join(corpo), "LGPD, quem é quem")


def riscos():
    corpo = [
        caixa_com_texto(24, 64, 212, 56, "Princípios", ("a filosofia",)),
        caixa_com_texto(
            252,
            64,
            212,
            56,
            "Estrutura",
            ("liderança no centro",),
        ),
        caixa_com_texto(480, 64, 216, 56, "Processo", ("o passo a passo",)),
    ]
    passos = ["Contexto", "Identificar", "Analisar", "Avaliar", "Tratar"]
    for indice, passo in enumerate(passos):
        x = 24 + indice * 138
        destaque = passo in ("Analisar", "Avaliar")
        corpo.append(
            caixa_com_texto(
                x,
                152,
                122,
                44,
                passo,
                (),
                ROXO_FUNDO if destaque else FUNDO_ALTO,
                ROXO if destaque else BORDA,
                ROXO_CLARO if destaque else TEXTO,
            )
        )
        if indice < len(passos) - 1:
            corpo.append(seta(x + 124, 174, x + 136, 174))
    corpo.append(
        rotulo(24, 134, "Comunicar e consultar, monitorar e analisar criticamente permeiam tudo", 11, TEXTO_FRACO)
    )
    corpo.append(
        rotulo(24, 228, "Análise dá o número. Avaliação dá a decisão.", 13, ROXO_CLARO, "600")
    )
    tratamentos = [
        ("Evitar", "não fazer"),
        ("Mitigar", "probabilidade ou consequência"),
        ("Transferir", "não elimina o reputacional"),
        ("Aceitar", "por decisão informada"),
    ]
    for indice, (nome, nota) in enumerate(tratamentos):
        y = 252 + indice * 26
        corpo.append(rotulo(24, y, nome, 12, TEXTO, "600"))
        corpo.append(rotulo(120, y, nota, 12, TEXTO_FRACO))
    corpo.append(
        rotulo(
            400,
            330,
            "A ISO 31000 não é certificável. Quem certifica é a 27001.",
            12,
            AMBAR,
        )
    )
    return documento(720, 352, "".join(corpo), "ISO 31000, da norma ao tratamento")


def contratacoes():
    fases = [
        ("Planejamento", "DOD assinado pela área demandante", "estudos preliminares,", "análise de riscos e TR"),
        ("Seleção", "do fornecedor", "", ""),
        ("Gestão", "do contrato", "", ""),
    ]
    corpo = []
    for indice, (nome, um, dois, tres) in enumerate(fases):
        x = 24 + indice * 232
        linhas = tuple(linha for linha in (um, dois, tres) if linha)
        corpo.append(
            caixa_com_texto(
                x,
                64,
                216,
                110,
                nome,
                linhas,
                ROXO_FUNDO if indice == 0 else FUNDO_ALTO,
                ROXO if indice == 0 else BORDA,
                ROXO_CLARO if indice == 0 else TEXTO,
            )
        )
        if indice < 2:
            corpo.append(seta(x + 218, 118, x + 230, 118))
    corpo.append(rotulo(24, 206, "Equipe de Planejamento da Contratação", 13, TEXTO, "600"))
    for indice, papel in enumerate(("Demandante", "Técnico", "Administrativo")):
        corpo.append(
            caixa_com_texto(24 + indice * 160, 220, 148, 40, papel, (), FUNDO_ALTO, BORDA)
        )
    corpo.append(
        rotulo(
            24,
            292,
            "Não é a TI sozinha que planeja a compra da TI. Resolução CNJ 182/2013.",
            12,
            TEXTO_FRACO,
        )
    )
    return documento(720, 314, "".join(corpo), "Contratação de TIC no Judiciário")


def devops():
    corpo = [
        f'<polygon points="200,64 320,210 80,210" fill="{FUNDO_ALTO}" stroke="{BORDA}" stroke-width="1.5"/>',
        f'<line x1="140" y1="138" x2="260" y2="138" stroke="{BORDA}" stroke-width="1.5"/>',
        f'<line x1="110" y1="174" x2="290" y2="174" stroke="{BORDA}" stroke-width="1.5"/>',
        rotulo(200, 104, "ponta a ponta", 12, TEXTO_FRACO, "400", "middle"),
        rotulo(200, 162, "integração", 12, TEXTO_FRACO, "400", "middle"),
        rotulo(200, 198, "unitários", 13, TEXTO, "600", "middle"),
        rotulo(80, 236, "Inverter dá o cone de sorvete:", 12, AMBAR),
        rotulo(80, 254, "lento, caro e instável.", 12, AMBAR),
        rotulo(380, 60, "As quatro métricas DORA", 13, TEXTO, "600"),
        rotulo(380, 86, "Velocidade", 12, ROXO_CLARO, "600"),
        caixa_com_texto(380, 96, 150, 40, "Frequência", (), FUNDO_ALTO, BORDA),
        caixa_com_texto(546, 96, 150, 40, "Tempo de espera", (), FUNDO_ALTO, BORDA),
        rotulo(380, 162, "Estabilidade", 12, VERDE, "600"),
        caixa_com_texto(380, 172, 150, 40, "Taxa de falha", (), FUNDO_ALTO, BORDA),
        caixa_com_texto(546, 172, 150, 40, "Tempo para restaurar", (), FUNDO_ALTO, BORDA),
        rotulo(380, 240, "Velocidade e estabilidade andam juntas:", 12, TEXTO_FRACO),
        rotulo(380, 258, "quem entrega mais vezes quebra menos,", 12, TEXTO_FRACO),
        rotulo(380, 276, "porque entrega pedaços menores.", 12, TEXTO_FRACO),
    ]
    return documento(
        720,
        300,
        "".join(corpo),
        "A pirâmide de testes e as métricas DORA",
    )


DIAGRAMAS = {
    "cobit.svg": cobit,
    "itil.svg": itil,
    "custodia.svg": custodia,
    "planejamento.svg": planejamento,
    "lgpd.svg": lgpd,
    "riscos.svg": riscos,
    "contratacoes.svg": contratacoes,
    "devops.svg": devops,
}

if __name__ == "__main__":
    SAIDA.mkdir(parents=True, exist_ok=True)
    for nome, funcao in DIAGRAMAS.items():
        gravar(nome, funcao())
