import json
import os
import re
import urllib.request

import boto3

CAMINHO_SENHA = "/config/estudos/senha"
CAMINHO_CHAVE_CLAUDE = "/config/agamatec/claude/apiKey"
CAMINHO_CHAVE_OPENAI = "/config/agamatec/openai/openaiSecretKey"
MODELO = os.environ.get("MODELO", "claude-sonnet-5-5")
VOZ_PADRAO = os.environ.get("VOZ", "alloy")
LIMITE_DE_TEXTO = 20000
LIMITE_DE_ROTEIRO = 4000

_parametros = {}
_cliente_ssm = boto3.client("ssm")


def parametro(caminho):
    if caminho not in _parametros:
        resposta = _cliente_ssm.get_parameter(Name=caminho, WithDecryption=True)
        _parametros[caminho] = resposta["Parameter"]["Value"]
    return _parametros[caminho]


def resposta_json(codigo, corpo):
    return {
        "statusCode": codigo,
        "headers": {"content-type": "application/json; charset=utf-8"},
        "body": json.dumps(corpo, ensure_ascii=False),
    }


def chamar_claude(prompt, maximo_de_saida=4000):
    corpo = json.dumps(
        {
            "model": MODELO,
            "max_tokens": maximo_de_saida,
            "messages": [{"role": "user", "content": prompt}],
        }
    ).encode("utf-8")
    requisicao = urllib.request.Request(
        "https://api.anthropic.com/v1/messages",
        data=corpo,
        headers={
            "x-api-key": parametro(CAMINHO_CHAVE_CLAUDE),
            "anthropic-version": "2023-06-01",
            "content-type": "application/json",
        },
    )
    with urllib.request.urlopen(requisicao, timeout=170) as retorno:
        dados = json.loads(retorno.read())
    return "".join(
        bloco.get("text", "") for bloco in dados.get("content", [])
    )


def extrair_json(texto):
    limpo = texto.strip()
    cerca = re.search(r"```(?:json)?\s*(.*?)```", limpo, re.S)
    if cerca:
        limpo = cerca.group(1).strip()
    inicio = limpo.find("{")
    fim = limpo.rfind("}")
    if inicio == -1 or fim == -1:
        raise ValueError("a resposta do modelo não trouxe JSON")
    return json.loads(limpo[inicio : fim + 1])


def montar_prompt(pedido):
    espelho = "\n".join(
        f"- {item['id']} (vale {item['peso']} de 10): {item['ponto']}"
        for item in pedido["espelho"]
    )
    return f"""Você é examinador da Fundação VUNESP corrigindo a prova discursiva de estudo de caso do concurso do Tribunal Regional Federal da 3ª Região, cargo de Analista Judiciário em Análise de Sistemas de Informação.

Regras da prova, do edital:
- uma questão prática, resposta em no máximo {pedido['linhasMaximas']} linhas manuscritas
- nota de 0 a 10, habilitado quem alcança 5,00, abaixo disso é eliminado
- o item 9.38 manda avaliar conhecimento e capacidade teórico-prática de desenvolver a proposta com precisão, clareza, coerência e objetividade, além da organização do texto, da análise e da síntese dos fatos, da correção gramatical, do raciocínio, da fundamentação, da consistência e da capacidade de interpretação e exposição

Distribuição de pontos que você deve seguir:
- Conteúdo e fundamentação: 5,0 pontos, apurados pela cobertura do espelho de resposta abaixo, proporcionalmente ao peso de cada item
- Organização do texto e aderência à estrutura: 2,0 pontos
- Clareza, concisão e objetividade: 1,5 ponto
- Correção gramatical e norma-padrão: 1,5 ponto

Estrutura esperada, contra a qual o texto deve ser conferido:
1. Enquadramento: 2 a 3 linhas nomeando o problema e a norma ou modelo aplicável
2. Desenvolvimento: um bloco por pergunta do comando, na ordem do comando, cada um com o que o caso apresenta, o fundamento nominal e a medida concreta
3. Fecho: 2 a 3 linhas com o resultado esperado, sem repetir o que já foi dito

Caso: {pedido['titulo']}

Comando dado ao candidato:
{pedido['comando']}

Espelho de resposta, com os pesos:
{espelho}

Texto do candidato, com {pedido.get('linhasEstimadas', 0)} linhas estimadas:
\"\"\"
{pedido['texto']}
\"\"\"

Corrija com rigor de banca, sem generosidade e sem crueldade. Item do espelho só é "sim" quando o candidato de fato enunciou o conteúdo; mencionar a sigla sem aplicar ao caso é "parcial". Aponte erros gramaticais reais, citando o trecho. Se o texto passou do limite de linhas, desconte em organização e diga quanto.

Responda somente com um JSON neste formato, em português do Brasil, sem travessões e sem emojis:
{{
  "nota": número de 0 a 10 com uma casa decimal,
  "criterios": [
    {{"nome": "Conteúdo e fundamentação", "peso": 5.0, "nota": número, "comentario": "duas ou três frases diretas"}},
    {{"nome": "Organização do texto", "peso": 2.0, "nota": número, "comentario": "..."}},
    {{"nome": "Clareza, concisão e objetividade", "peso": 1.5, "nota": número, "comentario": "..."}},
    {{"nome": "Correção gramatical", "peso": 1.5, "nota": número, "comentario": "..."}}
  ],
  "espelho": [
    {{"id": "id do item", "situacao": "sim ou parcial ou nao", "comentario": "o que faltou, ou o trecho em que foi atendido"}}
  ],
  "receita": [
    {{"parte": "Enquadramento", "situacao": "ok ou fraco ou ausente", "trecho": "o trecho do candidato que ocupa esse lugar, ou vazio", "comentario": "como encaixar melhor"}},
    {{"parte": "Desenvolvimento, bloco a)", "situacao": "...", "trecho": "...", "comentario": "..."}},
    {{"parte": "Fecho", "situacao": "...", "trecho": "...", "comentario": "..."}}
  ],
  "ajustes": [
    {{"trecho": "trecho literal do candidato", "problema": "o que está errado", "sugestao": "como ficaria"}}
  ],
  "linhasEstimadas": número,
  "veredito": "um parágrafo curto dizendo onde a nota foi perdida e qual é a única mudança que mais subiria a nota"
}}

A soma das notas dos critérios tem que bater com o campo nota. Inclua um objeto em "receita" para cada pergunta do comando, além do enquadramento e do fecho. Em "ajustes", no máximo seis entradas, as mais caras."""


def corrigir(pedido):
    texto = (pedido.get("texto") or "").strip()
    if len(texto) < 200:
        return resposta_json(400, {"erro": "texto curto demais"})
    if len(texto) > LIMITE_DE_TEXTO:
        return resposta_json(400, {"erro": "texto longo demais"})

    bruto = chamar_claude(montar_prompt(pedido))
    try:
        correcao = extrair_json(bruto)
    except Exception as erro:
        return resposta_json(
            502, {"erro": f"não consegui ler a correção do modelo: {erro}"}
        )
    return resposta_json(200, correcao)


def gerar_audio(pedido):
    roteiro = (pedido.get("roteiro") or "").strip()
    if not roteiro:
        return resposta_json(400, {"erro": "roteiro vazio"})
    if len(roteiro) > LIMITE_DE_ROTEIRO:
        return resposta_json(
            400,
            {"erro": f"roteiro acima de {LIMITE_DE_ROTEIRO} caracteres"},
        )

    corpo = json.dumps(
        {
            "model": "tts-1",
            "input": roteiro,
            "voice": pedido.get("voz") or VOZ_PADRAO,
            "response_format": "mp3",
        }
    ).encode("utf-8")
    requisicao = urllib.request.Request(
        "https://api.openai.com/v1/audio/speech",
        data=corpo,
        headers={
            "Authorization": f"Bearer {parametro(CAMINHO_CHAVE_OPENAI)}",
            "Content-Type": "application/json",
        },
    )
    import base64

    with urllib.request.urlopen(requisicao, timeout=170) as retorno:
        audio = retorno.read()
    return {
        "statusCode": 200,
        "headers": {"content-type": "audio/mpeg"},
        "body": base64.b64encode(audio).decode("ascii"),
        "isBase64Encoded": True,
    }


def lambda_handler(evento, contexto):
    caminho = evento.get("rawPath", "")
    cabecalhos = {
        chave.lower(): valor for chave, valor in (evento.get("headers") or {}).items()
    }

    if evento.get("requestContext", {}).get("http", {}).get("method") == "OPTIONS":
        return {"statusCode": 204, "body": ""}

    if cabecalhos.get("x-senha", "") != parametro(CAMINHO_SENHA):
        return resposta_json(401, {"erro": "senha recusada"})

    try:
        pedido = json.loads(evento.get("body") or "{}")
    except json.JSONDecodeError:
        return resposta_json(400, {"erro": "corpo inválido"})

    try:
        if caminho.endswith("/corrigir"):
            return corrigir(pedido)
        if caminho.endswith("/gota"):
            return gerar_audio(pedido)
    except urllib.error.HTTPError as erro:
        detalhe = erro.read().decode("utf-8", "ignore")[:400]
        return resposta_json(
            502, {"erro": f"o provedor respondeu {erro.code}: {detalhe}"}
        )
    except Exception as erro:
        return resposta_json(500, {"erro": str(erro)})

    return resposta_json(404, {"erro": "rota desconhecida"})
