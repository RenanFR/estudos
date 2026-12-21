import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import linha_do_tempo

AULAS = pathlib.Path(__file__).resolve().parent / "aulas"


def main():
    pedidos = sys.argv[1:]
    for pedido in pedidos:
        descricao = json.loads((AULAS / f"{pedido}.json").read_text(encoding="utf-8"))
        destino = linha_do_tempo.CACHE / f"{pedido}.json"
        if destino.exists():
            print(f"{pedido}: já medido")
            continue
        linha = linha_do_tempo.LinhaDoTempo(
            descricao["roteiro"], descricao["audio"], pedido
        )
        print(f"{pedido}: {linha.duracao:.0f} segundos de áudio alinhados")


if __name__ == "__main__":
    main()
