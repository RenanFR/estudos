import json
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import cenas
import linha_do_tempo
import imagens
import pictogramas

CARICATOS = {"vinheta", "meme", "fala", "placa", "rotulado"}

FAIXAS = {
    "capa": (0, 0),
    "piramide": (3, 5),
    "cartoes": (2, 8),
    "fluxo": (2, 4),
    "lista": (3, 7),
    "contraste": (2, 2),
    "chips": (4, 24),
    "destaque": (1, 2),
    "tempo": (3, 6),
    "organograma": (3, 5),
    "camadas": (3, 6),
    "vinheta": (2, 4),
    "rotulado": (2, 4),
    "fala": (1, 3),
    "placa": (2, 4),
}

FAIXAS_DE_MEME = {
    "recusa_aceita": (2, 4),
    "cerebro": (3, 5),
    "tudo_bem": (3, 6),
    "dois_botoes": (2, 3),
}

LIMITES = {
    "capa": (0, 0),
    "piramide": (30, 60),
    "cartoes": (58, 86),
    "fluxo": (34, 54),
    "lista": (70, 100),
    "contraste": (60, 110),
    "chips": (32, 0),
    "destaque": (52, 70),
    "tempo": (34, 0),
    "organograma": (48, 70),
    "camadas": (60, 100),
    "vinheta": (40, 70),
    "meme": (56, 110),
    "rotulado": (44, 70),
    "fala": (95, 110),
    "placa": (58, 92),
}

PRECISA_DE_DESENHO = {"rotulado"}
MAIOR_PARADA = 25.0
LINHAS_DE_CARTOES = 2


def conferir(caminho):
    erros = []
    avisos = []
    descricao = json.loads(pathlib.Path(caminho).read_text(encoding="utf-8"))

    for chave in ("nome", "cabecalho", "roteiro", "audio", "saida", "cenas"):
        if not descricao.get(chave):
            erros.append(f"falta a chave '{chave}' no topo do descritor")
    if erros:
        return descricao, erros, avisos

    for chave in ("roteiro", "audio"):
        if not pathlib.Path(descricao[chave]).exists():
            erros.append(f"o arquivo de {chave} não existe: {descricao[chave]}")

    roteiro = ""
    if pathlib.Path(descricao["roteiro"]).exists():
        roteiro = pathlib.Path(descricao["roteiro"]).read_text(encoding="utf-8")

    cenas = descricao["cenas"]
    if cenas[0]["tipo"] != "capa":
        erros.append("a primeira cena precisa ser do tipo capa")

    posicao_anterior = -1
    marcas_vistas = {}
    caricatas = 0
    memes = 0

    for numero, cena in enumerate(cenas, start=1):
        tipo = cena.get("tipo")
        onde = f"cena {numero} ({tipo})"
        if tipo not in FAIXAS and tipo != "meme":
            erros.append(f"{onde}: tipo desconhecido")
            continue
        if tipo in CARICATOS:
            caricatas += 1
        if tipo == "chips" and len(cena.get("elementos", [])) < 8:
            avisos.append(
                f"cena {numero}: chips com poucos itens deixa o quadro vazio, "
                "uma lista com texto de apoio rende mais"
            )
        if tipo == "cartoes" and len(cena.get("elementos", [])) < 3:
            avisos.append(
                f"cena {numero}: cartoes com 2 caixas deixa o quadro arejado demais"
            )
        if tipo == "cartoes":
            colunas = cena.get("colunas", 2)
            linhas = math.ceil(len(cena.get("elementos", [])) / colunas)
            if linhas == 2 and len(cena.get("elementos", [])) % colunas == 1:
                avisos.append(
                    f"cena {numero}: a última linha de cartoes fica com uma caixa "
                    "sozinha, o que lê torto. Mude o número de colunas"
                )
            if linhas > LINHAS_DE_CARTOES:
                erros.append(
                    f"{onde}: {len(cena.get('elementos', []))} caixas em {colunas} colunas "
                    f"dão {linhas} linhas, e a partir da terceira o motor desenha fora do quadro. "
                    "Aumente o número de colunas"
                )
        if tipo == "meme":
            memes += 1
            formato = cena.get("formato", "recusa_aceita")
            if formato not in FAIXAS_DE_MEME:
                erros.append(f"{onde}: formato de meme desconhecido: {formato}")
                continue
            minimo, maximo = FAIXAS_DE_MEME[formato]
        else:
            minimo, maximo = FAIXAS[tipo]

        if not cena.get("titulo"):
            erros.append(f"{onde}: sem título")

        if tipo in PRECISA_DE_DESENHO and not cena.get("desenho") and not cena.get("imagem"):
            erros.append(f"{onde}: este tipo exige a chave 'desenho' ou 'imagem' na cena")
        for nome_do_desenho in filter(None, [cena.get("desenho")]):
            if nome_do_desenho not in pictogramas.PICTOGRAMAS:
                erros.append(f"{onde}: pictograma inexistente: {nome_do_desenho}")

        elementos = cena.get("elementos", [])

        for fonte, lugar in [(cena, "na cena")] + [
            (elemento, f"no elemento {posicao + 1}")
            for posicao, elemento in enumerate(elementos)
        ]:
            chave_de_imagem = fonte.get("imagem")
            if chave_de_imagem and not imagens.existe(chave_de_imagem):
                erros.append(
                    f"{onde}: imagem fora do catálogo {lugar}: {chave_de_imagem}"
                )

        if tipo == "meme" and formato in ("cerebro", "recusa_aceita"):
            if any(elemento.get("imagem") for elemento in elementos):
                erros.append(
                    f"{onde}: o formato {formato} já é um meme desenhado, "
                    "imagem real aqui vira meme dentro de meme"
                )

        if not minimo <= len(elementos) <= maximo and tipo != "capa":
            erros.append(
                f"{onde}: tem {len(elementos)} elementos, o layout aceita de {minimo} a {maximo}"
            )

        limite_nome, limite_texto = LIMITES[tipo]
        trechos = []
        if tipo != "capa":
            if not cena.get("marca") and cena.get("segundos") is None:
                erros.append(f"{onde}: sem marca de início")
            elif cena.get("marca"):
                trechos.append(("marca da cena", cena["marca"]))

        for ordem, elemento in enumerate(elementos, start=1):
            rotulo_do_erro = f"{onde}, elemento {ordem}"
            if not elemento.get("titulo"):
                erros.append(f"{rotulo_do_erro}: sem título")
            if not elemento.get("marca") and elemento.get("segundos") is None:
                erros.append(f"{rotulo_do_erro}: sem marca")
            elif elemento.get("marca"):
                trechos.append((f"elemento {ordem}", elemento["marca"]))
            if tipo == "vinheta" and not elemento.get("desenho"):
                erros.append(f"{rotulo_do_erro}: vinheta exige 'desenho' em cada figura")
            desenho = elemento.get("desenho")
            if desenho and desenho not in pictogramas.PICTOGRAMAS:
                erros.append(f"{rotulo_do_erro}: pictograma inexistente: {desenho}")
            titulo = elemento.get("titulo", "")
            if limite_nome and len(titulo) > limite_nome:
                erros.append(
                    f"{rotulo_do_erro}: título com {len(titulo)} caracteres, "
                    f"o layout comporta {limite_nome}"
                )
            texto = elemento.get("texto", "")
            if texto and limite_texto and len(texto) > limite_texto:
                erros.append(
                    f"{rotulo_do_erro}: texto com {len(texto)} caracteres, "
                    f"o layout comporta {limite_texto}"
                )
            elif texto and not limite_texto:
                erros.append(f"{rotulo_do_erro}: este layout não exibe 'texto'")

        for rotulo_do_trecho, trecho in trechos:
            vezes = roteiro.count(trecho)
            if vezes != 1:
                erros.append(
                    f"{onde}, {rotulo_do_trecho}: o trecho aparece {vezes} vezes no roteiro: "
                    f"'{trecho[:60]}'"
                )
                continue
            posicao = roteiro.index(trecho)
            if trecho in marcas_vistas:
                erros.append(f"{onde}, {rotulo_do_trecho}: marca repetida no descritor")
            marcas_vistas[trecho] = posicao
            if posicao < posicao_anterior:
                erros.append(
                    f"{onde}, {rotulo_do_trecho}: a marca volta atrás no roteiro: "
                    f"'{trecho[:60]}'"
                )
            posicao_anterior = max(posicao_anterior, posicao)

    if caricatas < 5:
        erros.append(
            f"só {caricatas} cenas caricatas (vinheta, meme, fala, placa, rotulado); "
            "o pedido é no mínimo 5 por aula"
        )
    if not memes:
        erros.append("nenhuma cena do tipo meme na aula")

    return descricao, erros, avisos


def medir(descricao):
    cache = linha_do_tempo.CACHE / f"{descricao['nome']}.json"
    if not cache.exists():
        return ["a transcrição ainda não está medida, o ritmo não foi conferido"], []
    linha = linha_do_tempo.LinhaDoTempo(
        descricao["roteiro"], descricao["audio"], descricao["nome"]
    )
    tempos = []
    for cena in descricao["cenas"]:
        inicio = cenas.instante(linha, cena)
        tempos.append((inicio, cena["titulo"]))
        for elemento in cena.get("elementos", [])[1:]:
            tempos.append((max(cenas.instante(linha, elemento), inicio), cena["titulo"]))
    tempos.sort()
    paradas = []
    for posicao, (tempo, titulo) in enumerate(tempos):
        fim = tempos[posicao + 1][0] if posicao + 1 < len(tempos) else linha.duracao
        if fim - tempo > MAIOR_PARADA:
            paradas.append(
                f"a imagem fica {fim - tempo:.0f} segundos parada aos {tempo / 60:.1f} min, "
                f"em '{titulo}'"
            )
    resumo = [
        f"{len(descricao['cenas'])} cenas e {len(tempos)} trocas de imagem em "
        f"{linha.duracao / 60:.1f} minutos, uma a cada {linha.duracao / len(tempos):.1f} segundos"
    ]
    return resumo, paradas


def main():
    tudo_certo = True
    for caminho in sys.argv[1:]:
        print(f"== {caminho}")
        descricao, erros, avisos = conferir(caminho)
        for aviso in avisos:
            print(f"   aviso: {aviso}")
        for erro in erros:
            print(f"   erro: {erro}")
        if erros:
            tudo_certo = False
        paradas = []
        try:
            resumo, paradas = medir(descricao)
            for linha_de_resumo in resumo:
                print(f"   {linha_de_resumo}")
            for parada in paradas:
                print(f"   erro: {parada}")
        except Exception as falha:
            print(f"   erro: não deu para medir o ritmo com o descritor neste estado: {falha}")
            tudo_certo = False
        if paradas:
            tudo_certo = False
        if not erros and not paradas:
            print("   descritor aprovado")
    sys.exit(0 if tudo_certo else 1)


if __name__ == "__main__":
    main()
