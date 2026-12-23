class_name ConjuntosDePecas
## Conjuntos de tema: shape, trucks, rodas e lixa do mesmo tema acendem as rodas (RastroDoShape) e dão um
## bônus pequeno (até 3%). Cada peça diz a que conjunto pertence no próprio .tres (campo `conjunto`).

const TIPOS := ["deck", "trucks", "rodas", "lixa"]
const CONJUNTOS := {
	"fogo": {"nome": "FOGO", "cor": Color(1.0, 0.45, 0.1), "bonus": {"mult_dano": 0.03}},
	"glub": {"nome": "GLUB", "cor": Color(0.5, 1.0, 0.3), "bonus": {"raio_coleta": 0.03}},
	"lata_velha": {"nome": "LATA VELHA", "cor": Color(0.85, 0.72, 0.55), "bonus": {"vida_maxima": 3.0}},
	"barulho": {"nome": "BARULHO", "cor": Color(1.0, 0.85, 0.35), "bonus": {"janela_combo": 0.03}},
}


static func do_componente(id: String) -> String:
	var c: DadosDoComponente = BancoDeDados.componente(StringName(id))
	return c.conjunto if c else ""


## Conjunto fechado por estas peças ({tipo: id}), ou "".
static func completo(pecas: Dictionary) -> String:
	var tema := do_componente(String(pecas.get("deck", "")))
	if tema == "":
		return ""
	for tipo: String in TIPOS:
		if do_componente(String(pecas.get(tipo, ""))) != tema:
			return ""
	return tema


## O que falta pôr no skate para fechar o conjunto: [{"tipo", "peca": DadosDoComponente, "tenho"}].
static func faltam(tema: String, pecas: Dictionary) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for tipo: String in TIPOS:
		if do_componente(String(pecas.get(tipo, ""))) == tema:
			continue
		var melhor: DadosDoComponente = null
		for c: DadosDoComponente in BancoDeDados.componentes_do_tipo(tipo):
			if c.conjunto == tema and (melhor == null or (Salvamento.possui_peca(c.id) and not Salvamento.possui_peca(melhor.id))):
				melhor = c
		lista.append({"tipo": tipo, "peca": melhor, "tenho": melhor != null and Salvamento.possui_peca(melhor.id)})
	return lista
