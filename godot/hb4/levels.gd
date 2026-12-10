class_name Levels
## Dados das fases. Coordenadas no espaço do tabuleiro (400 x 560).
## spawn_x  : posição X da torneira
## cup      : posição X (centro) do balde
## ink      : tinta total (em pixels de traço)
## drops    : quantidade de gotas
## need     : fração das gotas que precisa chegar ao balde
## obstacles: retângulos {pos (centro), size, rot (radianos)}
## spikes   : intervalos [x1, x2] de espinhos no chão

static func get_all() -> Array:
    return [
        {
            "name": "Primeiro Pingar",
            "hint": "Desenhe uma rampa para guiar a água até o balde!",
            "spawn_x": 170.0, "cup": 250.0, "ink": 650.0, "drops": 60, "need": 0.5,
            "obstacles": [],
            "spikes": [[330.0, 400.0]],
        },
        {
            "name": "Desvio do Espinho",
            "hint": "Evite a barreira vertical e os espinhos no chão.",
            "spawn_x": 60.0, "cup": 340.0, "ink": 750.0, "drops": 60, "need": 0.5,
            "obstacles": [{"pos": Vector2(220, 420), "size": Vector2(22, 280), "rot": 0.0}],
            "spikes": [[60.0, 200.0]],
        },
        {
            "name": "Funil Torto",
            "hint": "A placa inclinada joga a água para o lado errado.",
            "spawn_x": 200.0, "cup": 70.0, "ink": 800.0, "drops": 60, "need": 0.5,
            "obstacles": [{"pos": Vector2(200, 250), "size": Vector2(130, 14), "rot": 0.35}],
            "spikes": [[140.0, 400.0]],
        },
        {
            "name": "Dois Muros",
            "hint": "Passe a água por cima de um muro e por baixo do outro.",
            "spawn_x": 70.0, "cup": 350.0, "ink": 900.0, "drops": 60, "need": 0.5,
            "obstacles": [
                {"pos": Vector2(170, 450), "size": Vector2(20, 220), "rot": 0.0},
                {"pos": Vector2(270, 170), "size": Vector2(20, 340), "rot": 0.0},
            ],
            "spikes": [[190.0, 250.0]],
        },
        {
            "name": "Chuva de Espinhos",
            "hint": "Estenda a rampa até o balde do outro lado.",
            "spawn_x": 340.0, "cup": 70.0, "ink": 800.0, "drops": 70, "need": 0.5,
            "obstacles": [{"pos": Vector2(260, 250), "size": Vector2(200, 14), "rot": -0.35}],
            "spikes": [[120.0, 330.0]],
        },
    ]
