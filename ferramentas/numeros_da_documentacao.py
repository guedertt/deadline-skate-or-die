"""Põe em documentacao/sistemas.md os números que vêm de dados/ (vida dos chefes, metas, totais) e confere se batem.

Uso (na raiz do projeto): python -I ferramentas/numeros_da_documentacao.py [--conferir]
--conferir não grava: só avisa (saída 1) onde o texto ficou velho. A bateria (ferramentas/qa/testes.sh) chama assim.
"""
import glob
import re
import sys

ARQUIVO = "documentacao/sistemas.md"


def ler(caminho):
    with open(caminho, encoding="utf-8") as arquivo:
        return arquivo.read()


def campo(texto, nome, padrao=""):
    achado = re.search(r"^%s = (.*)$" % nome, texto, re.M)
    return achado.group(1).strip().lstrip("&").strip('"') if achado else padrao


def milhar(n):
    return "{:,}".format(int(round(float(n)))).replace(",", ".")


def numeros():
    """[(o que é, regex com o número velho no grupo 2, número certo)]"""
    vida = {}
    for caminho in glob.glob("dados/chefes/*.tres"):
        t = ler(caminho)
        vida[campo(t, "id")] = campo(t, "vida")
    regras = []
    for pasta, nome in [("conquistas", "conquistas permanentes"), ("golpes", "golpes"), ("manobras", "manobras")]:
        regras.append(("total de " + pasta, r"(\*\*)(\d+)( %s\*\*)" % nome, str(len(glob.glob("dados/%s/*.tres" % pasta)))))
    for caminho in sorted(glob.glob("dados/fases/*.tres")):
        t = ler(caminho)
        nome = re.escape(campo(t, "nome"))
        vidas = "%s / %s" % (milhar(vida[re.findall(r'"(\w+)"', campo(t, "minichefes") + '"')[0]]), milhar(vida[campo(t, "chefe")]))
        regras.append(("vida do minichefe e do chefe em " + campo(t, "nome"), r"(\| %s \| [^|\n]+ \| [^|\n]+ \| )([\d./ ]+)( \|)" % nome, vidas))
        metas = re.findall(r"[\d.]+", campo(t, "metas_de_pontos").split("(", 1)[-1].replace(" ", ""))
        if metas:
            regras.append(("metas de " + campo(t, "nome"), r"(\| \d \| %s \| [\d:]+ \| )([\d./ ]+)( \|)" % nome, " / ".join(milhar(m) for m in metas)))
    return regras


def main():
    texto = ler(ARQUIVO)
    velhos = []
    for nome, padrao, certo in numeros():
        achados = re.findall(padrao, texto)
        if not achados:
            velhos.append("%s: não achei a frase em %s" % (nome, ARQUIVO))
            continue
        for achado in achados:
            if achado[1].strip() != certo:
                velhos.append("%s: está %s, o certo é %s" % (nome, achado[1].strip(), certo))
        texto = re.sub(padrao, lambda m: m.group(1) + certo + m.group(3), texto)
    if "--conferir" in sys.argv:
        for v in velhos:
            print("sistemas.md velho -> " + v)
        print("números da documentação: %s" % ("VELHOS" if velhos else "em dia"))
        return 1 if velhos else 0
    with open(ARQUIVO, "w", encoding="utf-8", newline="\n") as arquivo:
        arquivo.write(texto)
    print("\n".join(velhos) if velhos else "nada a mudar")
    return 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
