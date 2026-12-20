import bisect
import difflib
import json
import pathlib
import re
import subprocess
import unicodedata

RAIZ = pathlib.Path(__file__).resolve().parent
CACHE = RAIZ / "tempos"
PARAMETRO = "/config/agamatec/openai/openaiSecretKey"


def chave_da_openai():
    return subprocess.run(
        [
            "aws",
            "ssm",
            "get-parameter",
            "--name",
            PARAMETRO,
            "--with-decryption",
            "--profile",
            "agamatec",
            "--query",
            "Parameter.Value",
            "--output",
            "text",
        ],
        capture_output=True,
        text=True,
        check=True,
    ).stdout.strip()


def transcrever(audio, nome):
    CACHE.mkdir(exist_ok=True)
    destino = CACHE / f"{nome}.json"
    if destino.exists():
        return json.loads(destino.read_text(encoding="utf-8"))

    leve = CACHE / f"{nome}.mp3"
    subprocess.run(
        ["ffmpeg", "-v", "error", "-i", str(audio), "-ac", "1", "-b:a", "24k", "-y", str(leve)],
        check=True,
    )
    bruto = subprocess.run(
        [
            "curl",
            "-s",
            "https://api.openai.com/v1/audio/transcriptions",
            "-H",
            f"Authorization: Bearer {chave_da_openai()}",
            "-F",
            f"file=@{leve}",
            "-F",
            "model=whisper-1",
            "-F",
            "language=pt",
            "-F",
            "response_format=verbose_json",
        ],
        capture_output=True,
        text=True,
        check=True,
    ).stdout
    transcricao = json.loads(bruto)
    if "segments" not in transcricao:
        raise SystemExit(f"a transcrição falhou: {bruto[:300]}")
    destino.write_text(json.dumps(transcricao, ensure_ascii=False), encoding="utf-8")
    leve.unlink()
    return transcricao


def simplificar(palavra):
    palavra = unicodedata.normalize("NFKD", palavra.lower())
    palavra = "".join(letra for letra in palavra if not unicodedata.combining(letra))
    return re.sub(r"[^a-z0-9]", "", palavra)


class LinhaDoTempo:
    def __init__(self, roteiro, audio, nome):
        self.roteiro = pathlib.Path(roteiro).read_text(encoding="utf-8")
        transcricao = transcrever(audio, nome)
        self.duracao = float(transcricao["duration"])

        self.posicoes = []
        palavras_escritas = []
        for achado in re.finditer(r"\S+", self.roteiro):
            limpa = simplificar(achado.group())
            if limpa:
                palavras_escritas.append(limpa)
                self.posicoes.append(achado.start())

        palavras_faladas = []
        self.tempos = []
        for segmento in transcricao["segments"]:
            ditas = [simplificar(p) for p in segmento["text"].split()]
            ditas = [p for p in ditas if p]
            intervalo = segmento["end"] - segmento["start"]
            for indice, palavra in enumerate(ditas):
                palavras_faladas.append(palavra)
                self.tempos.append(
                    segmento["start"] + intervalo * indice / max(len(ditas), 1)
                )

        casador = difflib.SequenceMatcher(
            None, palavras_escritas, palavras_faladas, autojunk=False
        )
        self.blocos = [bloco for bloco in casador.get_matching_blocks() if bloco.size]
        self.comecos = [bloco.a for bloco in self.blocos]

    def segundos(self, trecho):
        ocorrencias = self.roteiro.count(trecho)
        if ocorrencias != 1:
            raise SystemExit(
                f"o trecho '{trecho[:52]}' aparece {ocorrencias} vezes no roteiro"
            )
        indice = bisect.bisect_left(self.posicoes, self.roteiro.index(trecho))
        inicio = max(bisect.bisect_right(self.comecos, indice) - 1, 0)
        for bloco in self.blocos[inicio:]:
            if bloco.a + bloco.size > indice:
                deslocamento = max(indice - bloco.a, 0)
                return self.tempos[min(bloco.b + deslocamento, len(self.tempos) - 1)]
        return self.duracao
