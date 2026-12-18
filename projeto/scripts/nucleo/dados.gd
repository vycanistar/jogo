extends Node
## Dados — carrega as tabelas de armas, modos e progressão da pasta res://dados/.
## As armas viram arquivos .tres na Fase 1; aqui fica só o carregador genérico.

const WEAPONS_DIR := "res://dados/armas/"

var weapons := {}  # id da arma -> Resource


func _ready() -> void:
	weapons = _load_resources_from(WEAPONS_DIR)
	print("[Dados] %d arma(s) carregada(s)." % weapons.size())


## Carrega todos os .tres de uma pasta e indexa pelo nome do arquivo.
func _load_resources_from(dir_path: String) -> Dictionary:
	var result := {}
	for file_name in ResourceLoader.list_directory(dir_path):
		if file_name.ends_with(".tres"):
			var res := load(dir_path + file_name)
			if res:
				result[file_name.get_basename()] = res
	return result
