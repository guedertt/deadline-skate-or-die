class_name TrofeusDasConquistas
extends OficinaDeObjetos
## O objeto de cada conquista, feito por código. Cada função `_id` desenha um; a TABELA diz o grupo e o que o
## objeto é. Conquista nova sem função aqui: o teste reprova.

const GRUPOS := ["COMBATE", "SKATE", "FASES", "TURMA 1", "TURMA 2"]
## Conquista → [grupo, o que o objeto é].
const TABELA := {
	"primeiro_sangue": [0, "dente de zumbi arrancado"], "mao_pesada": [0, "punho enfaixado"], "abatedor": [0, "colar de dentes"],
	"chute_de_rua": [0, "coturno"], "brigao": [0, "soqueira de cano"], "acougue": [0, "cutelo lascado"], "voadora": [0, "tênis com asa de papelão"],
	"rasteira": [0, "casca de banana"], "brigona": [0, "luva de boxe remendada"], "combo_a_pe": [0, "corrente de oito elos"],
	"terremoto": [0, "asfalto rachado com pegada"], "exterminador": [0, "dentadura de zumbi"], "elite_da_quebrada": [0, "olho de elite no pote"],
	"coveiro": [0, "pá de coveiro"],
	"na_manha": [1, "rodinha gasta"], "trilheiro": [1, "pedaço de corrimão torto"], "combo_5": [1, "cinco dominós caindo"],
	"manobreira": [1, "shape partido"], "combo_10": [1, "pilha estourada"], "rei_do_corrimao": [1, "coroa em cima do truck"], "girador": [1, "pião"],
	"combo_20": [1, "mola de vinte voltas"], "especialista": [1, "bomba de cinco pavios"], "pacto_com_o_asfalto": [1, "contrato carimbado"],
	"lingua_de_fogo": [1, "isqueiro aceso"],
	"cacador_de_minis": [2, "três plaquinhas de identidade"], "cacador_de_chefes": [2, "coroa de papelão"], "maratonista": [2, "relógio parado"],
	"sobrevivente": [2, "maleta de curativo"], "sucateiro": [2, "fardo de latas prensadas"], "lenda": [2, "taça feita de lata"],
	"doze_de_ouro": [2, "latinha dourada"], "rua_inteira": [2, "placa de rua arrancada"], "sol_na_cara": [2, "sol de óculos escuros"],
	"dentro_do_prazo": [2, "ampulheta"],
	"chifre_quente": [3, "chifre em chamas"], "cabra_da_peste": [3, "par de chifres na tábua"], "teimoso_que_nem_bode": [3, "cincerro de bode"],
	"rata_de_pista": [3, "ratoeira"], "coroa_de_esgoto": [3, "tampa de bueiro com coroa"], "rainha_do_esgoto": [3, "desentupidor dourado"],
	"alvara_vencido": [3, "capacete de obra rachado"], "parede_de_tijolo": [3, "três tijolos com massa"], "obra_embargada": [3, "cone de obra"],
	"cinco_estrelas": [4, "celular com cinco estrelas"], "entrega_no_prazo": [4, "mochila de entrega"], "motoboy_do_apocalipse": [4, "capacete de moto"],
	"ultima_musica": [4, "guitarra rachada"], "roda_punk": [4, "pulseira de espinhos"], "sem_chefe_sem_patrao": [4, "crachá rasgado"],
	"nao_larga_a_pista": [1, "boné de aba para cima"], "no_compasso": [4, "fone de duas latinhas"], "dono_do_recreio": [4, "sino da escola"],
	"mae_ja_chamou": [4, "janta fria com bilhete"],
	"mao_na_roda": [0, "mão agarrada numa roda"], "linha_final": [1, "placa da Linha Final"], "fora_de_orbita": [1, "skate em volta de um planeta"],
	"olho_vivo": [1, "olho mágico de porta"], "fugitivo": [2, "algema aberta com grampo"], "todos_os_sabores": [2, "cinco pastilhas no palito"],
}


static func tem(id: String) -> bool:
	return TABELA.has(id) and TrofeusDasConquistas.new().has_method("_" + id)


static func construir(id: String) -> MeshInstance3D:
	var o := TrofeusDasConquistas.new()
	if tem(id):
		o.call("_" + id)
	return o.modelo()


## Objeto pequeno da recompensa que não é peça do skate nem gente.
static func recompensa(tipo: String, cor := Constantes.COR_AMARELO) -> MeshInstance3D:
	var o := TrofeusDasConquistas.new()
	if tipo == "latinhas":
		for p: Vector3 in [Vector3(-24, -8, -10), Vector3(24, -10, -6), Vector3(0, 0, 14)]:
			o.lata(p, 16, 52, GOSMA)
	else:
		o.fita(cor)
	return o.modelo()


static func do_grupo(grupo: int) -> Array[DadosDaConquista]:
	var lista: Array[DadosDaConquista] = []
	for c: DadosDaConquista in BancoDeDados.conquistas():
		if TABELA.get(String(c.id), [0])[0] == grupo:
			lista.append(c)
	return lista


# --- Combate --------------------------------------------------------------------------------------------
func _primeiro_sangue() -> void:
	dente(Vector3(0, 44, 0), 90, 58)
	bola(Vector3(-20, -44, 0), Vector3(9, 7, 8), GOSMA, 6, 4)
	bola(Vector3(21, -40, 2), Vector3(7, 9, 7), GOSMA, 6, 4)
	caixa(Vector3(8, 26, 24), Vector3(5, 14, 6), Color("8a6a3a"), Vector3(0, 0, 24))


func _abatedor() -> void:
	aro(Vector3(0, 22, 0), 40, 1.8, COURO, 14, 0.5, 1.0, 0.75)
	cano(Vector3(-40, 22, 0), Vector3(-30, 48, 0), 1.8, COURO)
	cano(Vector3(40, 22, 0), Vector3(30, 48, 0), 1.8, COURO)
	for i in 5:
		var a := TAU * lerpf(0.56, 0.94, i / 4.0)
		dente(Vector3(cos(a) * 40, 25 + sin(a) * 30, 0), [28.0, 34.0, 42.0, 34.0, 28.0][i], [15.0, 18.0, 22.0, 18.0, 15.0][i], OSSO.darkened(0.06 * (i % 2)))


func _exterminador() -> void:
	for cima: float in [1.0, -1.0]:
		for i in 7:
			var a := PI * (i + 0.5) / 7.0
			var p := Vector3(cos(a) * 36, cima * 14, sin(a) * 30 - 8)
			bola(Vector3(p.x, cima * 24, p.z), Vector3(11, 12, 11), Color("c2566a"), 7, 5)
			cano(Vector3(p.x, cima * 18, p.z + 4), Vector3(p.x, cima * (2.0 if i % 3 else 7.0), p.z + 6), 5.5, OSSO if i != 4 else OURO, 5, 3.5 if i % 2 else 0.8)
	cano(Vector3(-36, 24, -10), Vector3(-36, -24, -10), 5, FERRO)
	cano(Vector3(36, 24, -10), Vector3(36, -24, -10), 5, FERRO)


func _coveiro() -> void:
	cano(Vector3(0, -8, 0), Vector3(0, 40, 0), 3.6, MADEIRA)
	cano(Vector3(-13, 44, 0), Vector3(13, 44, 0), 4, COURO)
	placa(pontos([-19, -4, 19, -4, 20, -28, 11, -44, 0, -50, -11, -44, -20, -28]), -2, 2, FERRO)
	caixa(Vector3(0, -8, 2), Vector3(8, 18, 7), FERRO_ESCURO)
	for p: Array in [[-7.0, -36.0, 10.0], [6.0, -32.0, 12.0], [0.0, -42.0, 9.0]]:
		bola(Vector3(p[0], p[1], 5), Vector3(p[2], p[2] * 0.7, 6), Color("5b3d28"), 6, 4)


func _mao_pesada() -> void:
	var pele := Color("d99a6c")
	caixa(Vector3(0, -34, 0), Vector3(30, 26, 26), pele)
	caixa(Vector3(0, 6, 0), Vector3(56, 42, 34), PAPEL)
	for i in 4:
		caixa(Vector3(-21 + i * 14, 28, 6), Vector3(12.5, 20, 34), pele.lightened(0.04 * (i % 2)))
	caixa(Vector3(-12, 12, 21), Vector3(38, 13, 12), pele, Vector3(0, 0, -14))
	for y: float in [-8.0, 0.0, 15.0]:
		caixa(Vector3(0, y, 0), Vector3(58, 2.4, 36), PAPEL.darkened(0.22), Vector3(0, 0, 5))
	caixa(Vector3(0, -22, 0), Vector3(36, 12, 30), PAPEL.darkened(0.08))
	caixa(Vector3(22, -36, 8), Vector3(8, 24, 3), PAPEL, Vector3(0, 0, 18))
	bola(Vector3(15, 30, 24), Vector3(6, 5, 2), GOSMA, 6, 4)


func _chute_de_rua() -> void:
	var cor := Color("3b2f2c")
	placa(pontos([-30, 46, 8, 46, 10, 4, 34, -8, 44, -20, 44, -34, -32, -34, -30, 0]), -15, 15, cor)
	placa(pontos([-34, -33, 47, -33, 47, -44, 6, -44, 4, -40, -8, -40, -10, -46, -34, -46]), -18, 18, Color("b08a4a"))
	caixa(Vector3(-11, 44, 0), Vector3(42, 8, 34), cor.lightened(0.14))
	for i in 4:
		caixa(Vector3(9, 34 - i * 10, 0), Vector3(5, 3, 26), OURO, Vector3(0, 0, 8))
	caixa(Vector3(34, -20, 0), Vector3(17, 17, 34), Color("57433b"))
	bola(Vector3(46, -26, 8), Vector3(6, 8, 7), GOSMA, 6, 4)


func _brigao() -> void:
	for i in 4:
		aro(Vector3(-31.5 + i * 21, 12, 0), 11.5, 5, FERRO, 9)
		cano(Vector3(-31.5 + i * 21, 24, 0), Vector3(-31.5 + i * 21, 37, 0), 6, FERRO.lightened(0.12), 6, 2.0)
	cano_torto([Vector3(-38, 2, 0), Vector3(-26, -22, 0), Vector3(26, -22, 0), Vector3(38, 2, 0)], 5.5, FERRO_ESCURO)
	cano(Vector3(-20, -22, 0), Vector3(20, -22, 0), 8, VERMELHO)


func _acougue() -> void:
	placa(pontos([-46, 34, 24, 38, 26, 0, 6, -4, 2, 2, -4, -5, -20, -6, -26, 0, -31, -7, -46, -6]), -2.5, 2.5, Color("b4b9c4"))
	placa(pontos([-46, 5, 26, 5, 26, 0, 6, -4, 2, 2, -4, -5, -20, -6, -26, 0, -31, -7, -46, -6]), -3, 3, Color("e6e9ef"))
	disco(Vector3(-36, 25, 0), 5, 6, TINTA, 8)
	caixa(Vector3(32, 8, 0), Vector3(16, 14, 9), FERRO_ESCURO, Vector3(0, 0, -38))
	cano(Vector3(30, 8, 0), Vector3(48, -38, 0), 6.5, COURO)
	for p: Array in [[-30.0, 12.0, 11.0], [-14.0, 6.0, 9.0], [-24.0, -12.0, 5.0], [-15.0, -18.0, 4.0]]:
		bola(Vector3(p[0], p[1], 2), Vector3(p[2], p[2] * 0.9, 3.5), GOSMA, 7, 4)


func _voadora() -> void:
	placa(pontos([-38, 14, -14, 16, -4, 4, 22, -4, 38, -12, 40, -24, -40, -24]), -14, 14, Color("d8453b"))
	placa(pontos([-42, -23, 43, -23, 44, -34, -42, -34]), -16, 16, PAPEL)
	for i in 4:
		caixa(Vector3(-2 + i * 7, 5 - i * 3.2, 0), Vector3(3, 3, 25), PAPEL, Vector3(0, 0, -20))
	caixa(Vector3(-26, 0, 14.5), Vector3(20, 5, 2), PAPEL, Vector3(0, 0, 30))
	caixa(Vector3(30, -18, 13), Vector3(14, 9, 6), Color("8d2a24"))
	for lado: float in [-1.0, 1.0]:
		placa(pontos([-24, 0, -8, 4, 2, 22, -8, 18, -4, 34, -18, 26, -18, 44, -32, 26, -36, 10]), lado * 15 - 1.2, lado * 15 + 1.2, PAPELAO)


func _rasteira() -> void:
	var casca := Color("f4c92e")
	cano(Vector3(0, -8, 0), Vector3(4, 36, 0), 11, casca, 7, 5)
	cano(Vector3(4, 36, 0), Vector3(8, 46, 0), 4.5, Color("7a5a20"), 6)
	for i in 4:
		var a := TAU * i / 4.0 + 0.5
		var d := Vector3(cos(a), 0, sin(a))
		var meio := d * 26
		var fim := d * 46 + Vector3(0, -30, 0)
		m.viga(Vector3(0, -4, 0) + d * 5, meio, Vector2(15, 4), casca)
		m.viga(meio, fim, Vector2(13, 4), casca.darkened(0.08))
		m.viga(meio - Vector3(0, 3.4, 0), fim - Vector3(0, 3.4, 0), Vector2(10, 2.4), Color("fff0b0"))
		bola(meio + Vector3(0, 2.4, 0), Vector3(3, 1.6, 3), Color("6d4a1c"), 5, 4)


func _brigona() -> void:
	var cor := Color("c9243a")
	bola(Vector3(0, 14, 0), Vector3(34, 32, 26), cor, 10, 7)
	bola(Vector3(-30, 2, 10), Vector3(13, 20, 13), cor.lightened(0.08), 8, 6)
	m.cilindro(Vector3(0, -40, 0), 24, 30, 10, cor.darkened(0.15), Vector3.ZERO, 21)
	m.cilindro(Vector3(0, -46, 0), 25.5, 11, 10, PAPEL)
	caixa(Vector3(10, 20, 23), Vector3(20, 18, 7), Color("5a8fb8"), Vector3(-8, 14, 12))
	for i in 4:
		caixa(Vector3(1 + i * 6, 30 - i * 1.0, 27 - i * 1.3), Vector3(1.6, 7, 2), TINTA, Vector3(0, 0, 14))
	for i in 3:
		caixa(Vector3(0, -30 + i * 8, 23), Vector3(20, 2, 3), PAPEL, Vector3(0, 0, 18 if i % 2 else -18))


func _combo_a_pe() -> void:
	for i in 8:
		var t := i / 7.0
		var c := Vector3(lerpf(-34, 34, t), 26 - sin(t * PI) * 58, 0)
		var antes := m.base
		var rumo := atan2(-cos(t * PI) * 58 * PI, 68.0)
		m.base = antes * Transform3D(Basis(Vector3(0, 0, 1), rumo) * Basis(Vector3.RIGHT, PI * 0.5 * (i % 2)), c)
		aro(Vector3.ZERO, 14, 3.6, FERRO if i % 2 else FERRO.lightened(0.18), 9, 0.0, 1.0, 0.62)
		m.base = antes


func _terremoto() -> void:
	var asfalto := Color("55555f")
	placa(pontos([-46, 6, -30, 38, -4, 42, -8, 20, 2, 6, -6, -8, 0, -38, -34, -34]), -8, 8, asfalto)
	placa(pontos([2, 44, 34, 34, 46, 4, 36, -32, 8, -40, 4, -8, 12, 6, 2, 22]), -10, 6, asfalto.lightened(0.05))
	placa(pontos([-28, 14, -18, 16, -12, 4, -15, -12, -25, -13, -30, 0]), 7, 9, TINTA)
	placa(pontos([-26, -17, -16, -16, -17, -27, -25, -27]), 7, 9, TINTA)
	for y: float in [26.0, 4.0, -18.0]:
		caixa(Vector3(26, y, 6.5), Vector3(6, 13, 2), OURO, Vector3(0, 0, -8))
	for p: Vector3 in [Vector3(-3, -46, 4), Vector3(14, -47, 0), Vector3(2, 34, 6)]:
		caixa(p, Vector3(8, 6, 7), asfalto.darkened(0.2), Vector3(20, 30, 40))


func _elite_da_quebrada() -> void:
	m.cilindro(Vector3(0, -46, 0), 30, 5, 12, Color("a8c4c0"))
	for i in 6:  # vidro: só as nervuras, para o olho aparecer
		var a := TAU * i / 6.0 + 0.26
		cano(Vector3(cos(a) * 30, -42, sin(a) * 30), Vector3(cos(a) * 30, 24, sin(a) * 30), 1.6, Color("cfe6e2"), 5)
	m.cilindro(Vector3(0, -41, 0), 27, 16, 12, GOSMA.darkened(0.15))
	bola(Vector3(0, 0, 2), Vector3(25, 25, 24), Color("f4efe0"), 11, 8)
	disco(Vector3(3, 2, 24), 12, 4, OURO, 10)
	disco(Vector3(3, 2, 26.5), 5.5, 3, TINTA, 8)
	for a: float in [2.4, 3.3, 4.2]:
		cano(Vector3(cos(a) * 22, sin(a) * 22, 12), Vector3(cos(a) * 12, sin(a) * 12, 21), 1.2, VERMELHO, 5)
	m.cilindro(Vector3(0, 24, 0), 32, 4, 12, Color("cfe6e2"))
	m.cilindro(Vector3(0, 28, 0), 33, 14, 12, LATAO)


# --- Skate ----------------------------------------------------------------------------------------------
func _na_manha() -> void:
	var creme := Color("efe2b4")
	disco(Vector3(0, 0, 0), 40, 30, creme, 14)
	disco(Vector3(0, 0, 0), 33, 38, creme.lightened(0.1), 14)
	disco(Vector3(0, 0, 0), 17, 40, FERRO, 12)
	disco(Vector3(0, 0, 0), 8, 42, TINTA, 8)
	caixa(Vector3(33, 22, 0), Vector3(16, 20, 32), creme.darkened(0.25), Vector3(0, 0, 34))  # o achatado da freada
	for i in 5:
		var a := TAU * i / 5.0
		disco(Vector3(cos(a) * 25, sin(a) * 25, 19), 3, 2, Color("e2552e"), 6)


func _trilheiro() -> void:
	cano_torto([Vector3(-48, 20, 0), Vector3(-20, 22, 0), Vector3(4, 10, 0), Vector3(22, 24, 0), Vector3(48, 30, 0)], 6, Color("e0b22c"))
	cano(Vector3(-32, 20, 0), Vector3(-32, -40, 0), 4.5, FERRO)
	cano(Vector3(34, 26, 0), Vector3(26, -18, 0), 4.5, FERRO)
	caixa(Vector3(-32, -42, 0), Vector3(26, 5, 20), FERRO_ESCURO)
	caixa(Vector3(-6, 21, 0), Vector3(26, 3, 5), FERRO.lightened(0.3), Vector3(0, 0, -24))
	bola(Vector3(25, -21, 0), Vector3(7, 5, 6), FERRUGEM, 6, 4)


func _rei_do_corrimao() -> void:
	caixa(Vector3(0, -36, 0), Vector3(44, 7, 30), FERRO_ESCURO)
	caixa(Vector3(0, -24, 0), Vector3(20, 18, 18), FERRO)
	cano(Vector3(-46, -14, 0), Vector3(46, -14, 0), 7, FERRO.lightened(0.1))
	caixa(Vector3(-6, -7, 0), Vector3(34, 3, 9), Color("f0f2f6"))
	for lado: float in [-1.0, 1.0]:
		cano(Vector3(lado * 34, -14, 0), Vector3(lado * 50, -14, 0), 13, Color("efe2b4"), 10)
	coroa(Vector3(0, -4, 0), 26, 44, OURO)


func _combo_5() -> void:
	for i in 5:
		var antes := m.base
		m.base = antes * Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad([-58.0, -44.0, -28.0, -12.0, 0.0][i])), Vector3(-36 + i * 17.0, -30, 0))
		caixa(Vector3(0, 27, 0), Vector3(8, 54, 30), OSSO)
		caixa(Vector3(0, 27, 0), Vector3(8.8, 2, 26), TINTA)
		for k in i + 1:
			var y: float = 41.0 if k < 3 else 13.0
			caixa(Vector3(0, y + (k % 3 - 1) * 7.0, (k % 3 - 1) * 8.0), Vector3(9.4, 5, 5), VERMELHO)
		m.base = antes
	caixa(Vector3(0, -34, 0), Vector3(96, 6, 38), MADEIRA)


func _manobreira() -> void:
	var estampa := Color("2f9fb0")
	placa(pontos([-14, 48, 4, 50, 15, 40, 16, 12, 8, 4, 4, 11, -3, 2, -9, 9, -16, 4, -17, 38]), -3, 3, estampa, MADEIRA)
	var antes := m.base
	m.base = antes * Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(24)), Vector3(4, -4, 4))
	placa(pontos([-16, -4, -9, 2, -3, -6, 4, 4, 9, -3, 16, 2, 16, -34, 8, -44, -8, -44, -16, -34]), -3, 3, estampa, MADEIRA)
	placa(pontos([-9, -10, 9, -10, 0, -30]), 2.8, 3.8, OURO)
	m.base = antes
	disco(Vector3(-1, 32, 3.4), 8, 1.4, OURO, 9)
	for x: float in [-9.0, 0.0, 8.0]:
		cano(Vector3(x, 6, 0), Vector3(x + 2, -5, 0), 1.6, Color("ecc78a"), 4, 0.3)


func _combo_10() -> void:
	m.cilindro(Vector3(0, -44, 0), 24, 60, 12, Color("26262e"))
	m.cilindro(Vector3(0, 16, 0), 24, 20, 12, LATAO)
	m.cilindro(Vector3(0, 36, 0), 9, 9, 8, FERRO)
	placa(pontos([4, 10, -14, -14, -2, -14, -8, -38, 14, -8, 2, -8, 10, 10]), 22, 27, OURO)
	for p: Array in [[-18.0, 14.0, 12.0], [15.0, 19.0, 9.0], [22.0, 4.0, 8.0]]:
		bola(Vector3(p[0], p[1], 17), Vector3(p[2], p[2], 7), GOSMA, 7, 5)
	cano(Vector3(-19, 8, 20), Vector3(-19, -18, 22), 4, GOSMA, 6, 6)


func _nao_larga_a_pista() -> void:
	var verde := Color("299e3d")
	m.cilindro(Vector3(0, -24, 0), 38, 26, 10, verde, Vector3.ZERO, 34)
	m.cilindro(Vector3(0, 2, 0), 34, 18, 10, verde.lightened(0.06), Vector3.ZERO, 14)
	bola(Vector3(0, 21, 0), Vector3(5, 4, 5), verde.darkened(0.25), 6, 4)
	caixa(Vector3(0, -2, 41), Vector3(56, 46, 5), verde.darkened(0.12), Vector3(-14, 0, 0))
	caixa(Vector3(0, -2, 44), Vector3(48, 38, 3), verde.lightened(0.35), Vector3(-14, 0, 0))
	for x: float in [-14.0, 14.0]:
		caixa(Vector3(x, -1, 46), Vector3(5, 26, 2), OURO, Vector3(-14, 0, 0))


func _mao_na_roda() -> void:
	var pele := Color("7f9a63")
	m.tubo(Vector3(0, -8, 10), 38, 18, 20, 14, PAPEL, Vector3(-90, 0, 0))
	m.tubo(Vector3(0, -8, 12), 18, 8, 16, 10, FERRO, Vector3(-90, 0, 0))
	cano(Vector3(30, 52, -8), Vector3(12, 22, -4), 11, pele)
	caixa(Vector3(32, 48, -8), Vector3(26, 14, 26), Color("56446a"), Vector3(0, 0, -32))
	caixa(Vector3(4, 22, -2), Vector3(34, 18, 24), pele)
	for i in 4:
		caixa(Vector3(-11 + i * 9.5, 13, 17), Vector3(8, 24, 8), pele.lightened(0.06), Vector3(-8, 0, 0))
		caixa(Vector3(-11 + i * 9.5, 1, 20), Vector3(6, 6, 4), COURO)


func _linha_final() -> void:
	for x: float in [-22.0, 22.0]:
		cano(Vector3(x, -50, 0), Vector3(x, 8, 0), 3, FERRO)
	caixa(Vector3(0, 22, 0), Vector3(92, 42, 8), Color("b3261e"))
	caixa(Vector3(0, 22, 4.6), Vector3(84, 34, 2), PAPEL)
	caixa(Vector3(0, 12, 6), Vector3(70, 5, 2), Color("b3261e"))
	for i in 4:  # as estações; a última é um X
		if i < 3:
			disco(Vector3(-32 + i * 20, 12, 7), 5.5, 3, TINTA, 8)
		else:
			for g: float in [45.0, -45.0]:
				caixa(Vector3(31, 12, 7.5), Vector3(17, 5, 3), TINTA, Vector3(0, 0, g))
	caixa(Vector3(-4, 28, 6), Vector3(56, 7, 2), TINTA)
	for i in 5:
		caixa(Vector3(-36 + i * 18, -40, 0), Vector3(8, 6, 34), MADEIRA)
	for z: float in [-9.0, 9.0]:
		caixa(Vector3(0, -35, z), Vector3(92, 5, 4), FERRO)


func _fora_de_orbita() -> void:
	bola(Vector3.ZERO, Vector3.ONE * 27, Color("6b52c8"), 10, 7)
	bola(Vector3(10, 10, 18), Vector3(9, 7, 8), Color("8d78e0"), 6, 4)
	m.tubo(Vector3(0, -1, 0), 48, 37, 3, 20, OURO, Vector3(24, 0, 16))
	caixa(Vector3(40, 34, 6), Vector3(34, 4, 10), Color("e8542f"), Vector3(0, 0, -38))
	for p: Vector3 in [Vector3(29, 38, 6), Vector3(45, 25, 6)]:
		bola(p, Vector3.ONE * 4.5, PAPEL, 6, 4)
	for p: Vector3 in [Vector3(-40, 34, 0), Vector3(-34, -38, 0), Vector3(38, -36, 0)]:
		placa(estrela(Vector2(p.x, p.y), 6), -1, 2, Color("fff3b0"))


func _olho_vivo() -> void:
	caixa(Vector3(0, 0, -6), Vector3(78, 96, 10), MADEIRA)
	for x: float in [-26.0, 0.0, 26.0]:
		caixa(Vector3(x, 0, -0.6), Vector3(1.6, 92, 2), MADEIRA.darkened(0.35))
	m.tubo(Vector3(0, 8, -1), 27, 20, 9, 14, OURO, Vector3(90, 0, 0))
	bola(Vector3(0, 8, 0), Vector3(20, 20, 13), Color("f6f0dc"), 10, 7)
	disco(Vector3(5, 10, 12), 9, 4, GOSMA, 10)
	caixa(Vector3(5, 10, 15), Vector3(3.6, 12, 3), TINTA)
	caixa(Vector3(0, -30, 1), Vector3(24, 13, 4), FERRO)
	caixa(Vector3(0, -30, 3.6), Vector3(17, 3, 2), TINTA)


func _fugitivo() -> void:
	aro(Vector3(-22, -10, 0), 24, 5, FERRO, 14)
	aro(Vector3(26, 6, 0), 24, 5, FERRO, 14, 0.12, 0.86)
	caixa(Vector3(-22, 17, 0), Vector3(17, 14, 12), FERRO.darkened(0.2))
	caixa(Vector3(-22, 17, 6.6), Vector3(3, 7, 1), TINTA)
	for i in 3:
		aro(Vector3(-5 + i * 6, 25 + i * 2.5, 0), 5.5, 1.8, FERRO.lightened(0.15), 8)
	cano(Vector3(-22, 17, 7), Vector3(-2, 48, 16), 1.6, OURO)  # o grampo de cabelo
	cano(Vector3(-22, 17, 10), Vector3(2, 45, 18), 1.6, OURO)
	for i in 3:
		bola(Vector3(38 + i * 5, 34 + i * 6, 3), Vector3.ONE * 2.4, FOGO[1], 5, 3)


func _todos_os_sabores() -> void:
	cano(Vector3(0, -54, 0), Vector3(0, 48, 0), 2.6, MADEIRA.lightened(0.25))
	var sabores := [Color("6fd13c"), Color("f2a52b"), Color("e8465a"), Color("58a8ea"), Color("b46be0")]
	for i in 5:
		var y := -32.0 + i * 18.0
		m.cilindro(Vector3(0, y - 7, 0), 25, 14, 12, sabores[i], Vector3(0, 0, -6 + 4 * (i % 3)))
		m.cilindro(Vector3(0, y + 6, 0), 21, 3, 12, sabores[i].lightened(0.3), Vector3(0, 0, -6 + 4 * (i % 3)))
	for p: Vector3 in [Vector3(-34, 30, 6), Vector3(33, 8, 4), Vector3(-31, -14, 8), Vector3(30, 46, 0)]:
		bola(p, Vector3.ONE * 4.5, Color("d8ffb0"), 6, 4)


func _no_compasso() -> void:
	aro(Vector3(0, 0, 0), 38, 3, FERRO, 14, 0.0, 0.5)
	for x: float in [-1.0, 1.0]:
		cano(Vector3(x * 38, 2, 0), Vector3(x * 38, -14, 0), 3, FERRO)
		cano(Vector3(x * 24, -22, 0), Vector3(x * 31, -22, 0), 20, TINTA, 10)
		cano(Vector3(x * 31, -22, 0), Vector3(x * 54, -22, 0), 17, VERMELHO if x < 0.0 else Color("59cc33"), 10)
		cano(Vector3(x * 39, -22, 0), Vector3(x * 46, -22, 0), 17.6, PAPEL, 10)
		cano(Vector3(x * 54, -22, 0), Vector3(x * 57, -22, 0), 14, FERRO, 10)


func _dono_do_recreio() -> void:
	m.cilindro(Vector3(0, -26, 0), 40, 8, 12, OURO.darkened(0.12), Vector3.ZERO, 36)
	m.cilindro(Vector3(0, -18, 0), 34, 40, 12, OURO, Vector3.ZERO, 18)
	bola(Vector3(0, 24, 0), Vector3(17, 8, 17), OURO.lightened(0.08), 10, 5)
	cano(Vector3(0, 28, 0), Vector3(0, 52, 0), 6, MADEIRA)
	bola(Vector3(0, -32, 0), Vector3(9, 9, 9), FERRO_ESCURO, 8, 5)
	cano_torto([Vector3(0, -38, 0), Vector3(6, -46, 6), Vector3(2, -54, 10)], 2.2, VERMELHO)


func _mae_ja_chamou() -> void:
	m.cilindro(Vector3(0, -30, 0), 30, 6, 14, PAPEL.darkened(0.08), Vector3.ZERO, 48)
	bola(Vector3(-16, -20, 4), Vector3(20, 11, 18), PAPEL, 8, 5)
	bola(Vector3(16, -20, 6), Vector3(17, 9, 16), COURO.darkened(0.2), 8, 5)
	caixa(Vector3(4, -18, -20), Vector3(30, 7, 16), MADEIRA.darkened(0.15), Vector3(0, 20, 8))
	cano(Vector3(30, -22, 24), Vector3(54, -4, 10), 2.4, FERRO)
	caixa(Vector3(0, 18, -22), Vector3(46, 44, 2), Color("ffe25a"), Vector3(-8, 0, 5))
	for y: float in [28.0, 18.0, 8.0]:
		caixa(Vector3(0, y, -20), Vector3(32 if y > 10.0 else 18, 3, 1.4), TINTA, Vector3(-8, 0, 5))


func _girador() -> void:
	cano(Vector3(0, 24, 0), Vector3(0, 48, 0), 4, MADEIRA)
	m.cilindro(Vector3(0, 10, 0), 40, 14, 14, VERMELHO, Vector3.ZERO, 12)
	m.cilindro(Vector3(0, -4, 0), 38, 14, 14, OURO, Vector3.ZERO, 40)
	m.cilindro(Vector3(0, -34, 0), 6, 30, 14, Color("2f7fb8"), Vector3.ZERO, 38)
	cano(Vector3(0, -34, 0), Vector3(0, -50, 0), 5, FERRO, 6, 0.6)
	cano_torto([Vector3(4, 40, 0), Vector3(20, 42, 6), Vector3(34, 34, 10), Vector3(46, 40, 6)], 1.5, PAPEL)


func _combo_20() -> void:
	var antes := Vector3.ZERO
	for i in 161:
		var t := i / 160.0
		var a := t * TAU * 20.0
		var r := 24.0 + 4.0 * sin(t * PI)
		var p := Vector3(cos(a) * r + sin(t * PI) * 12.0, lerpf(-44, 44, t), sin(a) * r)
		if i > 0:
			m.viga(antes, p, Vector2(2.6, 2.6), Color("cfd3dc") if (i / 8) % 2 else FERRO)
		antes = p


func _especialista() -> void:
	bola(Vector3(0, -10, 0), Vector3(36, 36, 36), Color("33303a"), 12, 8)
	m.cilindro(Vector3(0, 22, 0), 13, 9, 10, FERRO)
	for i in 5:
		var a := PI * (i + 0.5) / 5.0
		var fim := Vector3(cos(a) * 34, 34 + sin(a) * 12, sin(a) * 4)
		cano(Vector3(cos(a) * 8, 30, 0), fim, 1.8, PAPELAO, 5)
		chama(fim - Vector3(0, 3, 0), 15)
	bola(Vector3(-13, 4, 28), Vector3(8, 6, 5), Color("6d6976"), 6, 4)


func _pacto_com_o_asfalto() -> void:
	placa(pontos([-32, 38, 34, 42, 30, 10, 34, -30, 8, -34, -30, -30, -34, 4]), -1.6, 1.6, PAPEL)
	cano(Vector3(-37, 41, 0), Vector3(39, 45, 0), 6, PAPEL.darkened(0.14))
	for i in 5:
		caixa(Vector3(-2 - (i % 2) * 5, 27 - i * 8, 2), Vector3(48 - (i % 2) * 10, 2.4, 1), TINTA)
	disco(Vector3(16, -22, 3), 14, 5, VERMELHO, 9)
	for x: float in [-5.0, 0.0, 5.0]:  # tridente no carimbo
		caixa(Vector3(16 + x, -18, 6), Vector3(2, 10, 2), PAPEL)
	caixa(Vector3(16, -24, 6), Vector3(12, 2, 2), PAPEL)
	caixa(Vector3(16, -29, 6), Vector3(2, 9, 2), PAPEL)
	cano(Vector3(-28, -26, 4), Vector3(-6, -46, 10), 2.2, TINTA)


func _lingua_de_fogo() -> void:
	caixa(Vector3(0, -24, 0), Vector3(40, 48, 20), Color("b8332c"))
	caixa(Vector3(0, -26, 10.6), Vector3(24, 24, 1.6), OURO)
	caixa(Vector3(0, 5, 0), Vector3(32, 12, 16), FERRO)
	disco(Vector3(12, 14, 0), 6, 10, FERRO_ESCURO, 8)
	caixa(Vector3(32, 6, 0), Vector3(30, 40, 20), Color("b8332c").darkened(0.1), Vector3(0, 0, -70))
	chama(Vector3(-4, 10, 0), 40)


# --- Fases ----------------------------------------------------------------------------------------------
func _cacador_de_minis() -> void:
	aro(Vector3(0, 24, 0), 24, 1.5, FERRO, 12, 0.0, 1.0, 0.9)
	for i in 3:
		var antes := m.base
		m.base = antes * Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad([-32.0, 32.0, 0.0][i])), Vector3([-7.0, 7.0, 0.0][i], 4, [-4.0, 0.0, 5.0][i]))
		placa(pontos([-10, 0, 10, 0, 14, -6, 14, -44, 10, -50, -10, -50, -14, -44, -14, -6]), -1.6, 1.6, [FERRO, FERRO.lightened(0.12), LATAO][i])
		disco(Vector3(0, -7, 1.4), 3, 1.6, TINTA, 6)
		for k in 4:
			caixa(Vector3(-1, -18 - k * 7, 2), Vector3(17 - (k % 2) * 5, 2, 1), TINTA)
		m.base = antes


func _cacador_de_chefes() -> void:
	coroa(Vector3(0, -34, 0), 40, 68, PAPELAO, 7, VERMELHO)
	m.tubo(Vector3(0, -36, 0), 42, 38, 9, 14, PAPELAO.darkened(0.25))
	caixa(Vector3(16, -15, 36), Vector3(30, 10, 3), Color("d8d2b4"), Vector3(0, 24, 9))


func _maratonista() -> void:
	disco(Vector3.ZERO, 42, 14, LATAO, 14)
	disco(Vector3(0, 0, 5), 36, 8, PAPEL, 14)
	for i in 12:
		var a := TAU * i / 12.0
		caixa(Vector3(cos(a) * 30, sin(a) * 30, 9.4), Vector3(7 if i % 3 == 0 else 4, 2.2, 1), TINTA, Vector3(0, 0, rad_to_deg(a)))
	m.viga(Vector3(0, 0, 10.5), Vector3(0, 25, 10.5), Vector2(3.4, 1.4), TINTA)
	m.viga(Vector3(0, 0, 11), Vector3(-15, 9, 11), Vector2(4.4, 1.4), TINTA)
	disco(Vector3(0, 0, 11.5), 4, 2, VERMELHO, 8)
	for r: Array in [[4.0, -6.0, 20.0, -14.0], [20.0, -14.0, 14.0, -32.0], [20.0, -14.0, 34.0, -8.0]]:  # vidro trincado
		m.viga(Vector3(r[0], r[1], 9.6), Vector3(r[2], r[3], 9.6), Vector2(1.4, 0.8), Color("8a8f9a"))
	for lado: float in [-1.0, 1.0]:
		cano(Vector3(lado * 14, 38, 0), Vector3(lado * 22, 47, 0), 4, LATAO)
		bola(Vector3(lado * 24, 46, 0), Vector3(11, 9, 9), LATAO.lightened(0.1), 8, 5)
		cano(Vector3(lado * 24, -34, 0), Vector3(lado * 32, -48, 0), 4, LATAO)


func _sobrevivente() -> void:
	caixa(Vector3(0, -8, 0), Vector3(84, 54, 28), PAPEL)
	caixa(Vector3(0, -8, 0), Vector3(86, 4, 30), FERRO)
	aro(Vector3(0, 18, 0), 15, 3, FERRO_ESCURO, 8, 0.0, 0.5)
	caixa(Vector3(0, -8, 14.6), Vector3(11, 36, 3), VERMELHO)
	caixa(Vector3(0, -8, 14.7), Vector3(36, 11, 3), VERMELHO)
	for x: float in [-32.0, 32.0]:
		caixa(Vector3(x, -6, 15), Vector3(8, 11, 4), LATAO)
	bola(Vector3(-32, -28, 13), Vector3(12, 9, 4), GOSMA, 7, 4)
	caixa(Vector3(30, 14, 14), Vector3(28, 9, 2), Color("d9a77a"), Vector3(0, 0, -28))


func _sucateiro() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var cores := [GOSMA, VERMELHO, FERRO, OURO, Color("3f86c4"), GOSMA.darkened(0.2)]
	caixa(Vector3.ZERO, Vector3(66, 58, 52), FERRO_ESCURO)
	for face in 3:
		for i in 12:
			var u := -24.0 + (i % 4) * 16.0
			var v := -19.0 + (i / 4) * 19.0
			var medida := Vector3(rng.randf_range(13, 17), rng.randf_range(13, 18), rng.randf_range(6, 12))
			var giro := Vector3(rng.randf_range(-12, 12), rng.randf_range(-12, 12), rng.randf_range(-16, 16))
			var cor: Color = cores[rng.randi() % cores.size()]
			match face:
				0:
					caixa(Vector3(u * 1.1, v, 28), medida, cor, giro)
				1:
					caixa(Vector3(u * 1.1, v, -28), medida, cor, giro)
				2:
					caixa(Vector3(u * 1.1, 30, v), Vector3(medida.x, medida.z, medida.y), cor, giro)
	for x: float in [-20.0, 20.0]:
		caixa(Vector3(x, 0, 0), Vector3(4, 78, 72), TINTA)


func _lenda() -> void:
	caixa(Vector3(0, -42, 0), Vector3(46, 13, 34), MADEIRA)
	caixa(Vector3(0, -42, 17.5), Vector3(26, 7, 1.6), OURO)
	lata(Vector3(0, -22, 0), 10, 28, GOSMA)
	m.cilindro(Vector3(0, -8, 0), 11, 44, 12, OURO, Vector3.ZERO, 31)
	m.tubo(Vector3(0, 36, 0), 33, 27, 6, 12, OURO.lightened(0.2))
	for lado: float in [-1.0, 1.0]:
		aro(Vector3(lado * 28, 17, 0), 15, 3, OURO, 9, 0.75 if lado > 0 else 0.25, 1.25 if lado > 0 else 0.75)
	placa(estrela(Vector2(0, 18), 13), 22, 27, VERMELHO)


func _doze_de_ouro() -> void:
	lata(Vector3.ZERO, 24, 80, OURO, Color("a86f12"))
	placa(estrela(Vector2(0, 0), 11), 22, 27, Color("fff3b0"))
	for p: Array in [[-36.0, 28.0, 9.0], [38.0, 4.0, 7.0], [30.0, 40.0, 10.0], [-34.0, -26.0, 7.0]]:
		var r: float = p[2]
		var brilho := PackedVector2Array()
		for i in 8:
			brilho.append(Vector2(p[0], p[1]) + Vector2.from_angle(TAU * i / 8.0) * r * (1.0 if i % 2 == 0 else 0.32))
		placa(brilho, -1, 1, Color("fff3b0"))


func _rua_inteira() -> void:
	cano(Vector3(-4, -50, 0), Vector3(2, 46, 0), 4, FERRO)
	placa(pontos([-46, 40, 48, 44, 47, 20, -47, 16]), 4, 8, Color("2c62a8"))
	placa(pontos([-34, 10, 34, 8, 34, -12, -35, -10]), -8, -4, Color("2c62a8").darkened(0.1))
	for i in 6:  # uma faixa por fase
		caixa(Vector3(-34 + i * 13.5, 29.5 + i * 0.6, 8.6), Vector3(8, 11, 1.4), PAPEL)
	bola(Vector3(-4, -46, 0), Vector3(18, 9, 15), Color("77777f"), 7, 4)


func _sol_na_cara() -> void:
	for i in 10:
		var d := Vector2.from_angle(TAU * i / 10.0)
		var l := d.orthogonal() * 7.0
		placa(PackedVector2Array([d * 28 + l, d * 28 - l, d * (49 if i % 2 else 42)]), -4, 4, FOGO[1])
	disco(Vector3.ZERO, 31, 14, OURO, 14)
	for lado: float in [-1.0, 1.0]:
		placa(pontos([lado * 3, 11, lado * 25, 12, lado * 23, -3, lado * 13, -7, lado * 5, -3]), 7, 12, TINTA)
		caixa(Vector3(lado * 18, 7, 12.4), Vector3(7, 2, 1), Color("7f8797"), Vector3(0, 0, 30))
	caixa(Vector3(0, 9, 9), Vector3(10, 3, 4), TINTA)
	aro(Vector3(0, -9, 8), 12, 1.8, Color("a8501a"), 7, 0.55, 0.95)


func _dentro_do_prazo() -> void:
	for y: float in [-46.0, 38.0]:
		m.cilindro(Vector3(0, y, 0), 32, 8, 10, MADEIRA)
	for i in 3:
		var a := TAU * i / 3.0 + PI * 0.5
		cano(Vector3(cos(a) * 27, -40, sin(a) * -27), Vector3(cos(a) * 27, 40, sin(a) * -27), 3, COURO)
	var vidro := Color("bfe0e4")
	m.cilindro(Vector3(0, 0, 0), 4, 38, 10, vidro, Vector3.ZERO, 22)
	m.cilindro(Vector3(0, -38, 0), 22, 38, 10, vidro, Vector3.ZERO, 4)
	m.cilindro(Vector3(0, 0, 0), 4.6, 12, 10, FOGO[1], Vector3.ZERO, 11.4)
	m.cilindro(Vector3(0, -38.5, 0), 23, 15, 10, FOGO[1], Vector3.ZERO, 15.6)


# --- Skatistas ------------------------------------------------------------------------------------------
func _chifre(raiz: Vector3, lado: float) -> void:
	var cor := Color("d8c08c")
	var caminho := [Vector3(0, 0, 0), Vector3(12, 16, 0), Vector3(26, 22, 0), Vector3(37, 14, 2), Vector3(40, 0, 6)]
	for i in 4:
		var de: Vector3 = caminho[i] * Vector3(lado, 1, 1) + raiz
		var ate: Vector3 = caminho[i + 1] * Vector3(lado, 1, 1) + raiz
		cano(de, ate, [10.0, 8.6, 6.6, 4.4][i], cor.darkened(0.07 * (i % 2)), 7, [8.6, 6.6, 4.4, 0.6][i])


func _cabra_da_peste() -> void:
	placa(pontos([-22, 18, 22, 18, 26, -6, 14, -34, 0, -44, -14, -34, -26, -6]), -8, 0, MADEIRA)
	placa(pontos([-17, 13, 17, 13, 20, -6, 10, -28, 0, -36, -10, -28, -20, -6]), -1, 3, COURO)
	_chifre(Vector3(8, 6, 6), 1.0)
	_chifre(Vector3(-8, 6, 6), -1.0)
	caixa(Vector3(0, 4, 6), Vector3(22, 13, 9), Color("e9e4da"))
	placa(estrela(Vector2(0, -17), 9), 2, 6, OURO)


func _chifre_quente() -> void:
	chama(Vector3(4, -18, -10), 68)
	var caminho := [Vector3(-20, -40, 4), Vector3(-6, -14, 6), Vector3(12, 4, 6), Vector3(24, 22, 6), Vector3(24, 42, 6)]
	for i in 4:
		cano(caminho[i], caminho[i + 1], [17.0, 14.0, 10.5, 6.5][i], [Color("4a3428"), Color("7a4c2c"), Color("c26a2c"), FOGO[2]][i], 8, [14.0, 10.5, 6.5, 0.8][i])
	disco(Vector3(-20, -40, 4), 18, 9, OSSO, 9)


func _teimoso_que_nem_bode() -> void:
	m.cilindro(Vector3(0, -34, 0), 34, 52, 8, LATAO.darkened(0.12), Vector3.ZERO, 20)
	m.tubo(Vector3(0, -40, 0), 37, 30, 9, 8, LATAO)
	aro(Vector3(0, 22, 0), 13, 4, COURO, 8, 0.0, 0.5)
	bola(Vector3(0, -42, 0), Vector3(9, 9, 9), FERRO_ESCURO, 7, 5)
	caixa(Vector3(0, 21, 0), Vector3(86, 11, 5), COURO, Vector3(0, 0, 4))
	caixa(Vector3(34, 23, 3), Vector3(15, 17, 4), FERRO)
	bola(Vector3(14, -14, 25), Vector3(9, 7, 4), LATAO.darkened(0.4), 6, 4)


func _rata_de_pista() -> void:
	caixa(Vector3(0, -8, 0), Vector3(58, 84, 8), MADEIRA)
	cano(Vector3(-24, -4, 7), Vector3(24, -4, 7), 4, FERRO)
	for i in 7:
		var antes := m.base
		m.base = antes * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-15 + i * 5, -4, 7))
		aro(Vector3.ZERO, 6.5, 1.1, FERRO.lightened(0.15), 6)
		m.base = antes
	cano_torto([Vector3(-24, -4, 8), Vector3(-24, 30, 10), Vector3(24, 30, 10), Vector3(24, -4, 8)], 2.2, FERRO)
	placa(pontos([-13, -20, 13, -20, 13, -42, -13, -42]), 4, 7, LATAO)
	placa(pontos([-10, -26, 11, -22, 10, -38, -11, -38]), 7, 16, Color("f6c63c"))
	disco(Vector3(-3, -32, 16), 3, 2, Color("c8921e"), 7)
	cano_torto([Vector3(16, 24, 12), Vector3(26, 38, 14), Vector3(18, 48, 12)], 2, Color("d58a94"))


func _coroa_de_esgoto() -> void:
	disco(Vector3(0, -8, 0), 40, 9, FERRO_ESCURO, 16)
	aro(Vector3(0, -8, 5), 35, 2.6, FERRO, 16)
	for i in 5:
		for k in 5:
			var p := Vector3(-22 + i * 11, -30 + k * 11, 5.4)
			if Vector2(p.x, p.y + 8).length() < 29:
				caixa(p, Vector3(7, 3, 3), FERRO, Vector3(0, 0, 45 if (i + k) % 2 else -45))
	bola(Vector3(28, -34, 5), Vector3(12, 8, 5), GOSMA, 7, 4)
	var antes := m.base
	m.base = antes * Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(14)), Vector3(-10, 24, 0))
	coroa(Vector3.ZERO, 18, 26, OURO, 5)
	m.base = antes


func _rainha_do_esgoto() -> void:
	cano(Vector3(0, -14, 0), Vector3(0, 36, 0), 4, OURO)
	bola(Vector3(0, 41, 0), Vector3(9, 9, 9), VERMELHO, 7, 5)
	coroa(Vector3(0, 22, 0), 10, 14, OURO.lightened(0.15), 5)
	m.cilindro(Vector3(0, -26, 0), 24, 14, 10, Color("d6901e"), Vector3.ZERO, 8)
	m.tubo(Vector3(0, -46, 0), 30, 24, 20, 10, Color("c23a30"))
	bola(Vector3(20, -46, 14), Vector3(8, 6, 7), GOSMA, 6, 4)


func _alvara_vencido() -> void:
	var cor := Color("f2b21e")
	bola(Vector3(0, -8, 0), Vector3(36, 36, 38), cor, 12, 8)
	caixa(Vector3(0, -34, 0), Vector3(58, 24, 62), TINTA)
	m.cilindro(Vector3(0, -18, 6), 43, 5, 14, cor.darkened(0.08))
	caixa(Vector3(0, 21, 0), Vector3(11, 12, 58), cor.lightened(0.15))
	for r: Array in [[-24.0, 22.0, -14.0, 8.0], [-14.0, 8.0, -20.0, -6.0], [-14.0, 8.0, -4.0, 0.0]]:
		m.viga(Vector3(r[0], r[1], 26), Vector3(r[2], r[3], 33), Vector2(3, 6), TINTA)


func _tijolo(centro: Vector3, giro := Vector3.ZERO) -> void:
	var cor := Color("bb5232")
	caixa(centro, Vector3(50, 21, 28), cor, giro)
	var antes := m.base
	m.base = antes * Transform3D(Basis.from_euler(giro * (PI / 180.0)), centro)
	for x: float in [-15.0, 0.0, 15.0]:
		caixa(Vector3(x, 0, 14.3), Vector3(9, 11, 1.4), cor.darkened(0.5))
	m.base = antes


func _parede_de_tijolo() -> void:
	_tijolo(Vector3(-25, -22, 0))
	_tijolo(Vector3(26, -23, 1))
	caixa(Vector3(2, -9, 0), Vector3(96, 5, 24), Color("a7a39a"))
	_tijolo(Vector3(2, 5, 0), Vector3(0, -8, 3))
	bola(Vector3(-22, 18, 0), Vector3(8, 4, 8), Color("a7a39a"), 6, 4)
	placa(pontos([4, 20, 30, 18, 20, 44]), -1.4, 1.4, FERRO)
	cano(Vector3(20, 42, 0), Vector3(23, 50, 0), 3.5, MADEIRA)


func _obra_embargada() -> void:
	var laranja := Color("f06a24")
	caixa(Vector3(0, -44, 0), Vector3(70, 8, 70), Color("e0561e"))
	m.cilindro(Vector3(0, -40, 0), 27, 26, 12, laranja, Vector3.ZERO, 20)
	m.cilindro(Vector3(0, -14, 0), 20.6, 18, 12, PAPEL, Vector3.ZERO, 15)
	m.cilindro(Vector3(0, 4, 0), 14.6, 18, 12, laranja, Vector3.ZERO, 10)
	m.cilindro(Vector3(0, 22, 0), 10.4, 12, 12, PAPEL, Vector3.ZERO, 7)
	m.cilindro(Vector3(0, 34, 0), 7, 12, 12, laranja, Vector3.ZERO, 5)
	caixa(Vector3(0, -6, 21), Vector3(64, 9, 2), OURO, Vector3(0, 0, 14))
	for i in 5:
		caixa(Vector3(-25 + i * 12.4, -12 + i * 3.1, 22.4), Vector3(5, 9.4, 1), TINTA, Vector3(0, 0, 40))


func _entrega_no_prazo() -> void:
	var cor := Color("e23b2e")
	caixa(Vector3(0, -6, 0), Vector3(66, 68, 48), cor)
	caixa(Vector3(0, 30, 0), Vector3(70, 9, 52), cor.lightened(0.12))
	caixa(Vector3(0, 2, 24.4), Vector3(56, 5, 1.6), PAPEL)
	placa(pontos([-16, -12, 6, -12, 6, -6, 20, -17, 6, -28, 6, -22, -16, -22]), 24, 26.4, PAPEL)
	aro(Vector3(0, 34, 0), 12, 3, TINTA, 7, 0.0, 0.5)
	for x: float in [-22.0, 22.0]:
		cano_torto([Vector3(x, 22, -24), Vector3(x, 10, -36), Vector3(x, -24, -34), Vector3(x, -36, -24)], 3.4, TINTA)


func _motoboy_do_apocalipse() -> void:
	var cor := Color("2d6fb0")
	bola(Vector3(0, 2, 0), Vector3(38, 40, 40), cor, 12, 9)
	caixa(Vector3(0, -28, 4), Vector3(56, 22, 60), cor.darkened(0.12))
	caixa(Vector3(0, 5, 31), Vector3(56, 22, 24), TINTA)
	caixa(Vector3(-10, 10, 43.6), Vector3(18, 4, 1.4), Color("8fa7bd"), Vector3(0, 0, 14))
	caixa(Vector3(0, 40, 4), Vector3(12, 6, 58), PAPEL)
	caixa(Vector3(0, -28, 36), Vector3(26, 5, 4), FERRO)


func _cinco_estrelas() -> void:
	placa(pontos([-28, 48, 28, 48, 28, -48, -28, -48]), -4, 4, TINTA)
	placa(pontos([-23, 40, 23, 40, 23, -36, -23, -36]), 3, 5, Color("e8f1f4"))
	disco(Vector3(0, -42, 4), 3.4, 2, FERRO, 8)
	placa(estrela(Vector2(0, 20), 15), 5, 10, OURO)
	for p: Vector2 in [Vector2(-12, -4), Vector2(12, -4), Vector2(-12, -24), Vector2(12, -24)]:
		placa(estrela(p, 10.5), 5, 9, OURO)


func _ultima_musica() -> void:
	var antes := m.base
	m.base = antes * Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-32)).scaled(Vector3.ONE * 0.9), Vector3(-6, -6, 0))
	placa(pontos([-9, -4, -20, 10, -16, -8, -28, -36, -6, -26, 0, -42, 8, -26, 28, -34, 16, -8, 20, 8, 9, -4]), -4, 4, Color("d12f63"))
	caixa(Vector3(0, 22, 1), Vector3(8, 54, 6), MADEIRA)
	placa(pontos([-6, 48, 6, 48, 11, 60, 0, 56, -9, 62]), -3, 4, TINTA)
	for y: float in [-14.0, -23.0]:
		caixa(Vector3(0, y, 5), Vector3(15, 4, 3), TINTA)
	for x: float in [-2.4, 0.0, 2.4]:
		m.viga(Vector3(x, -26, 7), Vector3(x, 48, 5.4), Vector2(0.7, 0.7), PAPEL)
	for r: Array in [[18.0, -34.0, 12.0, -20.0], [12.0, -20.0, 18.0, -12.0], [12.0, -20.0, 4.0, -9.0]]:
		m.viga(Vector3(r[0], r[1], 4.4), Vector3(r[2], r[3], 4.4), Vector2(1.8, 1.2), TINTA)
	m.base = antes


func _roda_punk() -> void:
	var antes := m.base
	m.base = antes * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(24)), Vector3.ZERO)
	m.tubo(Vector3(0, -13, 0), 36, 32, 28, 16, TINTA.lightened(0.08))
	for fila: float in [-6.0, 8.0]:
		for i in 10:
			var a := TAU * (i + (0.5 if fila > 0 else 0.0)) / 10.0
			var d := Vector3(cos(a), 0, sin(a))
			cano(d * 35 + Vector3(0, fila, 0), d * 49 + Vector3(0, fila, 0), 5, FERRO.lightened(0.2), 6, 0.5)
	m.base = antes


func _sem_chefe_sem_patrao() -> void:
	aro(Vector3(0, 34, 0), 13, 1.8, Color("2f9f6a"), 8, 0.0, 1.0, 1.1)
	placa(pontos([-26, 22, -2, 22, -8, 8, 0, -4, -9, -16, -3, -42, -26, -42]), -2, 2, PAPEL)
	placa(pontos([6, 20, 32, 14, 24, -48, 2, -44, -2, -18, 7, -6, -1, 6]), -2, 2, PAPEL.darkened(0.05))
	disco(Vector3(-15, 2, 2.6), 8, 1.4, Color("b78a63"), 9)
	caixa(Vector3(-16, -13, 2.6), Vector3(17, 9, 1.4), Color("3a4f78"))
	for i in 3:
		caixa(Vector3(16 - i * 1.4, 2 - i * 11, 2.6), Vector3(17, 3, 1), TINTA, Vector3(0, 0, -12))
	caixa(Vector3(0, -30, 4), Vector3(56, 7, 1.6), VERMELHO, Vector3(0, 0, 22))
