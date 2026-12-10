class_name Baralho
extends RefCounted

# Baralho completo: 24 reações x 4 categorias (96 cartas) + 2 coringas + 3 simples troca + 3 dupla troca = 104 cartas.
# Cada carta de reação tem o campo "reacao" (1 a 24), usado para validar as trincas.

const CATEGORIAS = ["reagente", "produto", "representacao", "fique_sabendo"]
const TOTAL_REACOES = 24

var BARALHO_COMPLETO = [
	{
		"id": 1,
		"reacao": 1,
		"nome": "Gás Hidrogênio + Gás Oxigênio",
		"tipo_carta": "reagente",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r1/row-1-column-1.png"
	},
	{
		"id": 2,
		"reacao": 1,
		"nome": "Água",
		"tipo_carta": "produto",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r1/row-1-column-2.png"
	},
	{
		"id": 3,
		"reacao": 1,
		"nome": "Corpo Humano",
		"tipo_carta": "representacao",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r1/row-1-column-3.png"
	},
	{
		"id": 4,
		"reacao": 1,
		"nome": "Gás Hidrogênio + Gás Oxigênio -> Água",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r1/row-1-column-4.png"
	},
	{
		"id": 5,
		"reacao": 2,
		"nome": "Óxido de Cálcio + Água",
		"tipo_carta": "reagente",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r1/row-2-column-1.png"
	},
	{
		"id": 6,
		"reacao": 2,
		"nome": "Hidróxido de Cálcio",
		"tipo_carta": "produto",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r1/row-2-column-2.png"
	},
	{
		"id": 7,
		"reacao": 2,
		"nome": "Cal Hidratada",
		"tipo_carta": "representacao",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r1/row-2-column-3.png"
	},
	{
		"id": 8,
		"reacao": 2,
		"nome": "Óxido de Cálcio + Água -> Hidróxido de Cálcio",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r1/row-2-column-4.png"
	},
	{
		"id": 9,
		"reacao": 3,
		"nome": "Carbono Grafite + Gás Oxigênio",
		"tipo_carta": "reagente",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r2/row-1-column-1.png"
	},
	{
		"id": 10,
		"reacao": 3,
		"nome": "Dióxido de Carbono",
		"tipo_carta": "produto",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r2/row-1-column-2.png"
	},
	{
		"id": 11,
		"reacao": 3,
		"nome": "Cerveja",
		"tipo_carta": "representacao",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r2/row-1-column-3.png"
	},
	{
		"id": 12,
		"reacao": 3,
		"nome": "Carbono Grafite + Gás Oxigênio -> Dióxido de Carbono",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r2/row-1-column-4.png"
	},
	{
		"id": 13,
		"reacao": 4,
		"nome": "Ferro + Enxofre",
		"tipo_carta": "reagente",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r2/row-2-column-1.png"
	},
	{
		"id": 14,
		"reacao": 4,
		"nome": "Sulfeto de Ferro",
		"tipo_carta": "produto",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r2/row-2-column-2.png"
	},
	{
		"id": 15,
		"reacao": 4,
		"nome": "Pilha de Lítio",
		"tipo_carta": "representacao",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r2/row-2-column-3.png"
	},
	{
		"id": 16,
		"reacao": 4,
		"nome": "Ferro + Enxofre -> Sulfeto de Ferro",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r2/row-2-column-4.png"
	},
	{
		"id": 17,
		"reacao": 5,
		"nome": "Magnésio + Gás Oxigênio",
		"tipo_carta": "reagente",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r4/row-1-column-1.png"
	},
	{
		"id": 18,
		"reacao": 5,
		"nome": "Óxido de Magnésio",
		"tipo_carta": "produto",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r4/row-1-column-2.png"
	},
	{
		"id": 19,
		"reacao": 5,
		"nome": "Foguetes Sinalizadores",
		"tipo_carta": "representacao",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r4/row-1-column-3.png"
	},
	{
		"id": 20,
		"reacao": 5,
		"nome": "Magnésio + Gás Oxigênio -> Óxido de Magnésio",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r4/row-1-column-4.png"
	},
	{
		"id": 21,
		"reacao": 6,
		"nome": "Gás Nitrogênio + Gás Hidrogênio",
		"tipo_carta": "reagente",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r4/row-2-column-1.png"
	},
	{
		"id": 22,
		"reacao": 6,
		"nome": "Amônia",
		"tipo_carta": "produto",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r4/row-2-column-2.png"
	},
	{
		"id": 23,
		"reacao": 6,
		"nome": "Produtos de Limpeza",
		"tipo_carta": "representacao",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r4/row-2-column-3.png"
	},
	{
		"id": 24,
		"reacao": 6,
		"nome": "Gás Nitrogênio + Gás Hidrogênio -> Amônia",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "sintese",
		"cor": "verde",
		"caminho_arte": "res://artes_cartas/sintese/r4/row-2-column-4.png"
	},
	{
		"id": 25,
		"reacao": 7,
		"nome": "Ferro + Sulfato de Cobre",
		"tipo_carta": "reagente",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r13/row-1-column-1.png"
	},
	{
		"id": 26,
		"reacao": 7,
		"nome": "Sulfato de Ferro + Cobre",
		"tipo_carta": "produto",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r13/row-1-column-2.png"
	},
	{
		"id": 27,
		"reacao": 7,
		"nome": "Moedas",
		"tipo_carta": "representacao",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r13/row-1-column-3.png"
	},
	{
		"id": 28,
		"reacao": 7,
		"nome": "Ferro + Sulfato de Cobre -> Sulfato de Ferro + Cobre",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r13/row-1-column-4.png"
	},
	{
		"id": 29,
		"reacao": 8,
		"nome": "Sódio + Cloreto de Zinco",
		"tipo_carta": "reagente",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r13/row-2-column-1.png"
	},
	{
		"id": 30,
		"reacao": 8,
		"nome": "Cloreto de Sódio + Zinco",
		"tipo_carta": "produto",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r13/row-2-column-2.png"
	},
	{
		"id": 31,
		"reacao": 8,
		"nome": "Parafusos",
		"tipo_carta": "representacao",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r13/row-2-column-3.png"
	},
	{
		"id": 32,
		"reacao": 8,
		"nome": "Sódio + Cloreto de Zinco -> Cloreto de Sódio + Zinco",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r13/row-2-column-4.png"
	},
	{
		"id": 33,
		"reacao": 9,
		"nome": "Bromo + Sulfeto de Potássio",
		"tipo_carta": "reagente",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r5/row-1-column-1.png"
	},
	{
		"id": 34,
		"reacao": 9,
		"nome": "Brometo de Potássio + Enxofre",
		"tipo_carta": "produto",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r5/row-1-column-2.png"
	},
	{
		"id": 35,
		"reacao": 9,
		"nome": "Pólvora",
		"tipo_carta": "representacao",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r5/row-1-column-3.png"
	},
	{
		"id": 36,
		"reacao": 9,
		"nome": "Bromo + Sulfeto de Potássio -> Brometo de Potássio + Enxofre",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r5/row-1-column-4.png"
	},
	{
		"id": 37,
		"reacao": 10,
		"nome": "Cálcio + Sulfato de Ferro",
		"tipo_carta": "reagente",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r5/row-2-column-1.png"
	},
	{
		"id": 38,
		"reacao": 10,
		"nome": "Ferro + Sulfato de Cálcio",
		"tipo_carta": "produto",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r5/row-2-column-2.png"
	},
	{
		"id": 39,
		"reacao": 10,
		"nome": "Pregos",
		"tipo_carta": "representacao",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r5/row-2-column-3.png"
	},
	{
		"id": 40,
		"reacao": 10,
		"nome": "Cálcio + Sulfato de Ferro -> Ferro + Sulfato de Cálcio",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r5/row-2-column-4.png"
	},
	{
		"id": 41,
		"reacao": 11,
		"nome": "Bromo + Iodeto de Sódio",
		"tipo_carta": "reagente",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r6/row-1-column-1.png"
	},
	{
		"id": 42,
		"reacao": 11,
		"nome": "Gás Iodo + Brometo de Sódio",
		"tipo_carta": "produto",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r6/row-1-column-2.png"
	},
	{
		"id": 43,
		"reacao": 11,
		"nome": "Álcool Iodado",
		"tipo_carta": "representacao",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r6/row-1-column-3.png"
	},
	{
		"id": 44,
		"reacao": 11,
		"nome": "Bromo + Iodeto de Sódio -> Gás Iodo + Brometo de Sódio",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r6/row-1-column-4.png"
	},
	{
		"id": 45,
		"reacao": 12,
		"nome": "Zinco + Sulfato de Cromo",
		"tipo_carta": "reagente",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r6/row-2-column-1.png"
	},
	{
		"id": 46,
		"reacao": 12,
		"nome": "Cromo + Sulfato de Zinco",
		"tipo_carta": "produto",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r6/row-2-column-2.png"
	},
	{
		"id": 47,
		"reacao": 12,
		"nome": "Talheres de Aço Inox",
		"tipo_carta": "representacao",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r6/row-2-column-3.png"
	},
	{
		"id": 48,
		"reacao": 12,
		"nome": "Zinco + Sulfato de Cromo -> Cromo + Sulfato de Zinco",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "simples_troca",
		"cor": "amarelo",
		"caminho_arte": "res://artes_cartas/simples_troca/r6/row-2-column-4.png"
	},
	{
		"id": 49,
		"reacao": 13,
		"nome": "Ácido Clorídrico + Hidróxido de Sódio",
		"tipo_carta": "reagente",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r7/row-1-column-1.png"
	},
	{
		"id": 50,
		"reacao": 13,
		"nome": "Cloreto de Sódio + Água",
		"tipo_carta": "produto",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r7/row-1-column-2.png"
	},
	{
		"id": 51,
		"reacao": 13,
		"nome": "Sal de Cozinha",
		"tipo_carta": "representacao",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r7/row-1-column-3.png"
	},
	{
		"id": 52,
		"reacao": 13,
		"nome": "Ácido Clorídrico + Hidróxido de Sódio -> Cloreto de Sódio + Água",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r7/row-1-column-4.png"
	},
	{
		"id": 53,
		"reacao": 14,
		"nome": "Cloreto de Cobre + Ácido Sulfúrico",
		"tipo_carta": "reagente",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r7/row-2-column-1.png"
	},
	{
		"id": 54,
		"reacao": 14,
		"nome": "Sulfato de Cobre + Ácido Clorídrico",
		"tipo_carta": "produto",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r7/row-2-column-2.png"
	},
	{
		"id": 55,
		"reacao": 14,
		"nome": "Estômago",
		"tipo_carta": "representacao",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r7/row-2-column-3.png"
	},
	{
		"id": 56,
		"reacao": 14,
		"nome": "Cloreto de Cobre + Ácido Sulfúrico -> Sulfato de Cobre + Ácido Clorídrico",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r7/row-2-column-4.png"
	},
	{
		"id": 57,
		"reacao": 15,
		"nome": "Hidróxido de Sódio + Sulfato de Alumínio",
		"tipo_carta": "reagente",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r8/row-1-column-1.png"
	},
	{
		"id": 58,
		"reacao": 15,
		"nome": "Hidróxido de Alumínio + Sulfato de Sódio",
		"tipo_carta": "produto",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r8/row-1-column-2.png"
	},
	{
		"id": 59,
		"reacao": 15,
		"nome": "Medicamento Hidróxido de Alumínio",
		"tipo_carta": "representacao",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r8/row-1-column-3.png"
	},
	{
		"id": 60,
		"reacao": 15,
		"nome": "Hidróxido de Sódio + Sulfato de Alumínio -> Hidróxido de Alumínio + Sulfato de Sódio",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r8/row-1-column-4.png"
	},
	{
		"id": 61,
		"reacao": 16,
		"nome": "Cloreto de Sódio + Nitrato de Prata",
		"tipo_carta": "reagente",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r8/row-2-column-1.png"
	},
	{
		"id": 62,
		"reacao": 16,
		"nome": "Nitrato de Sódio + Cloreto de Prata",
		"tipo_carta": "produto",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r8/row-2-column-2.png"
	},
	{
		"id": 63,
		"reacao": 16,
		"nome": "Papel Fotográfico",
		"tipo_carta": "representacao",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r8/row-2-column-3.png"
	},
	{
		"id": 64,
		"reacao": 16,
		"nome": "Cloreto de Sódio + Nitrato de Prata -> Nitrato de Sódio + Cloreto de Prata",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r8/row-2-column-4.png"
	},
	{
		"id": 65,
		"reacao": 17,
		"nome": "Ácido Clorídrico + Sulfeto de Sódio",
		"tipo_carta": "reagente",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r9/row-1-column-1.png"
	},
	{
		"id": 66,
		"reacao": 17,
		"nome": "Sulfeto de Hidrogênio + Cloreto de Sódio",
		"tipo_carta": "produto",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r9/row-1-column-2.png"
	},
	{
		"id": 67,
		"reacao": 17,
		"nome": "Gás Tóxico",
		"tipo_carta": "representacao",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r9/row-1-column-3.png"
	},
	{
		"id": 68,
		"reacao": 17,
		"nome": "Ácido Clorídrico + Sulfeto de Sódio -> Sulfeto de Hidrogênio + Cloreto de Sódio",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r9/row-1-column-4.png"
	},
	{
		"id": 69,
		"reacao": 18,
		"nome": "Ácido Carbônico + Hidróxido de Sódio",
		"tipo_carta": "reagente",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r9/row-2-column-1.png"
	},
	{
		"id": 70,
		"reacao": 18,
		"nome": "Bicarbonato de Sódio + Água",
		"tipo_carta": "produto",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r9/row-2-column-2.png"
	},
	{
		"id": 71,
		"reacao": 18,
		"nome": "Fermento",
		"tipo_carta": "representacao",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r9/row-2-column-3.png"
	},
	{
		"id": 72,
		"reacao": 18,
		"nome": "Ácido Carbônico + Hidróxido de Sódio -> Bicarbonato de Sódio + Água",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "dupla_troca",
		"cor": "vermelho",
		"caminho_arte": "res://artes_cartas/dupla_troca/r9/row-2-column-4.png"
	},
	{
		"id": 73,
		"reacao": 19,
		"nome": "Azoteto de Sódio",
		"tipo_carta": "reagente",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r10/row-1-column-1.png"
	},
	{
		"id": 74,
		"reacao": 19,
		"nome": "Sódio + Gás Nitrogênio",
		"tipo_carta": "produto",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r10/row-1-column-2.png"
	},
	{
		"id": 75,
		"reacao": 19,
		"nome": "Airbags",
		"tipo_carta": "representacao",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r10/row-1-column-3.png"
	},
	{
		"id": 76,
		"reacao": 19,
		"nome": "Azoteto de Sódio -> Sódio + Gás Nitrogênio",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r10/row-1-column-4.png"
	},
	{
		"id": 77,
		"reacao": 20,
		"nome": "Gás Carbônico",
		"tipo_carta": "reagente",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r10/row-2-column-1.png"
	},
	{
		"id": 78,
		"reacao": 20,
		"nome": "Carbono Grafite + Gás Oxigênio",
		"tipo_carta": "produto",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r10/row-2-column-2.png"
	},
	{
		"id": 79,
		"reacao": 20,
		"nome": "Grafite de Lápis",
		"tipo_carta": "representacao",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r10/row-2-column-3.png"
	},
	{
		"id": 80,
		"reacao": 20,
		"nome": "Gás Carbônico -> Carbono Grafite + Gás Oxigênio",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r10/row-2-column-4.png"
	},
	{
		"id": 81,
		"reacao": 21,
		"nome": "Cloreto de Prata",
		"tipo_carta": "reagente",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r11/row-1-column-1.png"
	},
	{
		"id": 82,
		"reacao": 21,
		"nome": "Prata + Gás Cloro",
		"tipo_carta": "produto",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r11/row-1-column-2.png"
	},
	{
		"id": 83,
		"reacao": 21,
		"nome": "Jóia de Prata",
		"tipo_carta": "representacao",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r11/row-1-column-3.png"
	},
	{
		"id": 84,
		"reacao": 21,
		"nome": "Cloreto de Prata -> Prata + Gás Cloro",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r11/row-1-column-4.png"
	},
	{
		"id": 85,
		"reacao": 22,
		"nome": "Óxido de Cálcio",
		"tipo_carta": "reagente",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r11/row-2-column-1.png"
	},
	{
		"id": 86,
		"reacao": 22,
		"nome": "Cálcio + Gás Oxigênio",
		"tipo_carta": "produto",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r11/row-2-column-2.png"
	},
	{
		"id": 87,
		"reacao": 22,
		"nome": "Casca de Ovo",
		"tipo_carta": "representacao",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r11/row-2-column-3.png"
	},
	{
		"id": 88,
		"reacao": 22,
		"nome": "Óxido de Cálcio -> Cálcio + Gás Oxigênio",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r11/row-2-column-4.png"
	},
	{
		"id": 89,
		"reacao": 23,
		"nome": "Óxido de Mercúrio",
		"tipo_carta": "reagente",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r12/row-1-column-1.png"
	},
	{
		"id": 90,
		"reacao": 23,
		"nome": "Mercúrio + Gás Oxigênio",
		"tipo_carta": "produto",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r12/row-1-column-2.png"
	},
	{
		"id": 91,
		"reacao": 23,
		"nome": "Termômetro de Mercúrio",
		"tipo_carta": "representacao",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r12/row-1-column-3.png"
	},
	{
		"id": 92,
		"reacao": 23,
		"nome": "Óxido de Mercúrio -> Mercúrio + Gás Oxigênio",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r12/row-1-column-4.png"
	},
	{
		"id": 93,
		"reacao": 24,
		"nome": "Clorato de Potássio",
		"tipo_carta": "reagente",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r12/row-2-column-1.png"
	},
	{
		"id": 94,
		"reacao": 24,
		"nome": "Cloreto de Potássio + Gás Oxigênio",
		"tipo_carta": "produto",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r12/row-2-column-2.png"
	},
	{
		"id": 95,
		"reacao": 24,
		"nome": "Adubo para Plantas",
		"tipo_carta": "representacao",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r12/row-2-column-3.png"
	},
	{
		"id": 96,
		"reacao": 24,
		"nome": "Clorato de Potássio -> Cloreto de Potássio + Gás Oxigênio",
		"tipo_carta": "fique_sabendo",
		"subtipo_reacao": "decomposicao",
		"cor": "azul",
		"caminho_arte": "res://artes_cartas/decomposicao/r12/row-2-column-4.png"
	},
	{
		"id": 97,
		"nome": "Coringa",
		"tipo_carta": "especial",
		"subtipo_especial": "coringa",
		"habilidade": "Pode substituir qualquer carta para formar uma trinca.",
		"caminho_arte": "res://artes_cartas/especiais/esp_joker/Joker1.png"
	},
	{
		"id": 98,
		"nome": "Coringa",
		"tipo_carta": "especial",
		"subtipo_especial": "coringa",
		"habilidade": "Pode substituir qualquer carta para formar uma trinca.",
		"caminho_arte": "res://artes_cartas/especiais/esp_joker/Joker2.png"
	},
	{
		"id": 99,
		"nome": "Simples Troca",
		"tipo_carta": "especial",
		"subtipo_especial": "simples_troca",
		"habilidade": "Pegue uma carta de qualquer posição da pilha de descarte.",
		"caminho_arte": "res://artes_cartas/especiais/esp_simples_troca/row-1-column-2.png"
	},
	{
		"id": 100,
		"nome": "Simples Troca",
		"tipo_carta": "especial",
		"subtipo_especial": "simples_troca",
		"habilidade": "Pegue uma carta de qualquer posição da pilha de descarte.",
		"caminho_arte": "res://artes_cartas/especiais/esp_simples_troca/row-1-column-3.png"
	},
	{
		"id": 101,
		"nome": "Simples Troca",
		"tipo_carta": "especial",
		"subtipo_especial": "simples_troca",
		"habilidade": "Pegue uma carta de qualquer posição da pilha de descarte.",
		"caminho_arte": "res://artes_cartas/especiais/esp_simples_troca/row-1-column-4.png"
	},
	{
		"id": 102,
		"nome": "Dupla Troca",
		"tipo_carta": "especial",
		"subtipo_especial": "dupla_troca",
		"habilidade": "Pegue duas cartas de quaisquer posições da pilha de descarte.",
		"caminho_arte": "res://artes_cartas/especiais/esp_dupla_troca/row-2-column-2.png"
	},
	{
		"id": 103,
		"nome": "Dupla Troca",
		"tipo_carta": "especial",
		"subtipo_especial": "dupla_troca",
		"habilidade": "Pegue duas cartas de quaisquer posições da pilha de descarte.",
		"caminho_arte": "res://artes_cartas/especiais/esp_dupla_troca/row-2-column-3.png"
	},
	{
		"id": 104,
		"nome": "Dupla Troca",
		"tipo_carta": "especial",
		"subtipo_especial": "dupla_troca",
		"habilidade": "Pegue duas cartas de quaisquer posições da pilha de descarte.",
		"caminho_arte": "res://artes_cartas/especiais/esp_dupla_troca/row-2-column-4.png"
	}
]

func embaralhar() -> Array:
	# Cópia profunda: marcar "efeito_usado" numa partida não pode afetar a próxima
	var baralho_embaralhado = BARALHO_COMPLETO.duplicate(true)
	baralho_embaralhado.shuffle()
	return baralho_embaralhado
