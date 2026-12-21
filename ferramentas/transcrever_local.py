import json
import pathlib
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import linha_do_tempo

AULAS = pathlib.Path(__file__).resolve().parent / "aulas"
MODELO = pathlib.Path.home() / "whisper-models" / "ggml-small.bin"
TRABALHO = pathlib.Path("/private/tmp/claude-501/s/752776957142/scratchpad/whisper")


def transcrever(nome, audio):
    TRABALHO.mkdir(parents=True, exist_ok=True)
    onda = TRABALHO / f"{nome}.wav"
    subprocess.run(
        ["ffmpeg", "-v", "error", "-i", str(audio), "-ar", "16000", "-ac", "1",
         "-c:a", "pcm_s16le", "-y", str(onda)],
        check=True,
    )
    prefixo = TRABALHO / nome
    subprocess.run(
        ["whisper-cli", "-m", str(MODELO), "-f", str(onda), "-l", "pt",
         "-oj", "-of", str(prefixo), "-np"],
        check=True,
        capture_output=True,
    )
    bruto = json.loads(prefixo.with_suffix(".json").read_text(encoding="utf-8"))
    segmentos = []
    for trecho in bruto["transcription"]:
        segmentos.append(
            {
                "start": trecho["offsets"]["from"] / 1000.0,
                "end": trecho["offsets"]["to"] / 1000.0,
                "text": trecho["text"],
            }
        )
    duracao = float(
        subprocess.run(
            ["ffprobe", "-v", "error", "-show_entries", "format=duration",
             "-of", "csv=p=0", str(audio)],
            capture_output=True, text=True, check=True,
        ).stdout.strip()
    )
    linha_do_tempo.CACHE.mkdir(exist_ok=True)
    destino = linha_do_tempo.CACHE / f"{nome}.json"
    destino.write_text(
        json.dumps({"duration": duracao, "segments": segmentos}, ensure_ascii=False),
        encoding="utf-8",
    )
    onda.unlink()
    return duracao, len(segmentos)


def main():
    for nome in sys.argv[1:]:
        if (linha_do_tempo.CACHE / f"{nome}.json").exists():
            print(f"{nome}: já medido")
            continue
        descricao = json.loads((AULAS / f"{nome}.json").read_text(encoding="utf-8"))
        duracao, quantos = transcrever(nome, descricao["audio"])
        print(f"{nome}: {duracao:.0f} segundos em {quantos} segmentos, transcrito local")


if __name__ == "__main__":
    main()
