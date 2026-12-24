extends Node
## Barramento global de eventos (Autoload "Eventos").
## Os sistemas emitem sinais aqui e a interface/áudio/pontuação reagem, sem que um precise
## conhecer o outro diretamente. Isso evita dependências circulares entre scripts.

# --- Manobras e combos -------------------------------------------------------------
signal sequencia_digitada(tokens: PackedStringArray)
signal manobra_iniciada(manobra: DadosDaManobra)
signal manobra_executada(manobra: DadosDaManobra, dano: float, pontos: int, critico: bool)
signal manobra_falhou(motivo: String)
signal combo_atualizado(contagem: int, multiplicador: float, nomes: PackedStringArray, pontos: int)
signal combo_tempo(restante: float, total: float, pausado: bool)
signal combo_finalizado(contagem: int, pontos: int, interrompido: bool)
signal combo_especial(combo: DadosDoComboEspecial)
## Combo fechado com sucesso: `ganho` é o que de fato entrou na pontuação (com o Multiplicador de Rua).
signal combo_pontuado(contagem: int, ganho: int)
## Nova "manobra da vez" pichada pela cidade (null = acabou o tempo dela).
signal manobra_da_vez(manobra: DadosDaManobra, duracao: float)
signal equilibrio_alterado(valor: float, ativo: bool, tipo: String)
## Rodinhas da derrapada: cargas prontas, total e quanto da próxima já voltou (0 a 1).
signal cargas_da_derrapada(cargas: int, maximo: int, fracao: float)

# --- Combate --------------------------------------------------------------------------
signal dano_causado(posicao: Vector3, valor: float, critico: bool, cor: Color)
signal inimigo_morto(posicao: Vector3, dados: DadosDoInimigo, elite: bool)
signal jogador_ferido(dano: float, origem: Vector3)
signal vida_alterada(atual: float, maxima: float)
signal jogador_morreu
signal jogador_reviveu
signal escudo_alterado(pronto: bool)
signal modo_alterado(no_skate: bool)

# --- Progressão ------------------------------------------------------------------------
signal xp_alterada(atual: float, necessaria: float, nivel: int)
signal subiu_de_nivel(nivel: int)
signal melhoria_escolhida(melhoria: DadosDaMelhoria, nivel: int)
## Subiu sozinha, sem tela de cartas (muitos níveis de uma vez).
signal melhoria_automatica(melhoria: DadosDaMelhoria, nivel: int)
## Uma tela que cobre a fase (cartas, mochila) abriu ou fechou: o HUD some enquanto ela está aberta.
signal hud_coberto(coberto: bool)
signal pontuacao_alterada(pontos: int, multiplicador: float)
signal latinhas_alterados(quantidade: int)
signal abates_alterados(quantidade: int)
signal item_coletado(tipo: String, valor: float)

# --- Fase, chefes e sufoco ----------------------------------------------------------
signal fase_iniciada(dados: DadosDaFase)
signal horda_iniciada
## Ritmo das ondas (SistemaDeOndas): o respiro começou (duração em segundos) ou acabou.
signal respiro_iniciado(duracao: float)
signal respiro_terminado
## O jogador aguentou o sufoco inteiro.
signal amanheceu
signal chefe_surgiu(chefe: Node, dados: DadosDoChefe)
## Batida da música (ou do relógio interno, sem música). Não sai na pausa.
signal batida(numero: int)
signal chefe_derrotado(dados: DadosDoChefe)
## Um feito que a fase guarda no resultado (ex.: "goela_completa"). Abre saídas secretas.
signal feito_da_fase(id: String)
signal fase_concluida(resultado: Dictionary)

# --- Apresentação -------------------------------------------------------------------
signal tremer_camera(intensidade: float)
signal aviso(tipo: int, texto: String, dados: Dictionary)
## Tutorial: passo atual (título, explicação e ações/teclas), passo concluído e fim (pulado ou não).
signal tutorial_passo(indice: int, total: int, titulo: String, texto: String, acoes: PackedStringArray)
signal tutorial_passo_concluido(indice: int)
signal tutorial_encerrado(pulado: bool)
signal interacao_disponivel(texto: String)
## Gap nomeado concluído (primeira = primeira vez nesta fase).
signal gap_concluido(nome: String, primeira: bool)
## Jogador fora da área do bairro (avenida isolada): `restante` = segundos até a viatura vir.
signal area_proibida(ativo: bool, restante: float)
signal pausa_alterada(pausado: bool)
## A pessoa trocou de teclado/mouse para controle ou o contrário (as teclas da tela trocam).
signal dispositivo_alterado(controle: bool)

# --- Luta a pé e conquistas ---
signal golpe_executado(golpe: DadosDoGolpe, acertos: int, sequencia: int)
signal conquista_obtida(conquista: DadosDaConquista)
## Fita nova ("manobra:hardflip" ou "golpe:gancho"): já dá para usar.
signal fita_nova(alvo: String)
## Subiu de domínio (1 bronze, 2 prata, 3 ouro).
signal dominio_subiu(alvo: String, nivel: int)
