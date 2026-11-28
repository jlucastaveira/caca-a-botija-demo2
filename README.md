# Caça à Botija

Jogo 2D top-down feito na Godot 4.7.1 para a disciplina de desenvolvimento de jogos (UFC Campus Itapajé), com o tema **"Noites Cabulosas do Ceará"**.

Autor: João Lucas.

## O jogo

Um sertanejo explora a caatinga à noite com um candeeiro e cava montes de terra atrás de uma botija, enquanto almas penadas o perseguem.

- **Vitória:** cavar a cova que tem a botija (1 entre 7, sorteada a cada partida).
- **Derrota:** perder os 3 corações ou o tempo acabar (3 minutos, "o galo cantou").
- **Controles:** WASD ou setas andam (8 direções); Espaço ou clique esquerdo dá golpe de pá; E cava.

## Requisitos da Demo 2

| Requisito | Onde está |
|---|---|
| CharacterBody2D | Player e AlmaPenada |
| Camera2D | Player/Camera2D, com limites do mapa |
| TileMap | TileMapLayer Chao e Obstaculos, TileSet `tileset_sertao.tres` |
| Física (colisão) | Physics Layer no TileSet + StaticBody2D no cenário |
| Autotile | Terrain Set em Match Corners (areia e terra) |
| Inimigo com HitBox e HurtBox | AlmaPenada/HitBox e HurtBox; Player/HurtBox e HitBoxPa |
| Knockback | `player.gd` → `empurrar()` |

Extras: iluminação noturna, escavação, botija, telas de vitória e derrota, HUD, menu, música e efeitos, tempo até o amanhecer.

## Versão e configuração

- **Godot 4.7.1** (stable), GDScript.
- Renderizador **Compatibility** (`gl_compatibility`), necessário para o export Web.
- Viewport 640×360, janela 1280×720, stretch `canvas_items` + `keep`.
- Filtro de textura padrão: **Nearest** (pixel art).
- Cena principal: `res://ui/menu.tscn`.
- Ações de input: `mover_cima`, `mover_baixo`, `mover_esquerda`, `mover_direita`, `atacar` (Espaço + botão esquerdo do mouse), `cavar` (E).

## Estrutura de pastas

```
scenes/            world.tscn, player.tscn, alma_penada.tscn, ponto_escavacao.tscn
scenes/cenario/    mandacaru, arvore_seca, casa_taipa, poco, cerca (StaticBody2D)
scripts/           player.gd, alma_penada.gd, ponto_escavacao.gd, world.gd, hud.gd, menu.gd, tela_final.gd
ui/                menu.tscn, hud.tscn, vitoria.tscn, derrota.tscn
assets/sprites/    PNGs dos personagens e objetos (fundo transparente)
assets/tilesets/   tileset.png (Gray Cat Games) + tileset_sertao.tres (TileSet configurado)
assets/audio/      música (.ogg) e efeitos (.wav), todos CC0
CREDITOS.txt       autores e licenças dos assets
export_presets.cfg preset "Web" (sem threads)
```

## Cenas e nós

### Player (`scenes/player.tscn`, script `scripts/player.gd`)
```
Player (CharacterBody2D)  grupo "player"
├── AnimatedSprite2D   animações andar_baixo/cima/esquerda/direita, 4 quadros, 8 FPS, offset y -24
├── CollisionShape2D   retângulo 14×8 nos pés (y -4)
├── Camera2D           suavização ligada; limites left -320, top -192, right 960, bottom 544
├── LuzCandeeiro       PointLight2D âmbar (#f2a33a), GradientTexture2D radial, texture_scale 0.7, y -16
├── HurtBox (Area2D)   retângulo 12×24, y -14
├── HitBoxPa (Area2D)  grupo "hitbox_jogador", círculo r12, ligada por 0,2 s no golpe
├── SomDano, SomGolpe  AudioStreamPlayer
```
- `@export velocidade = 80`, `@export vida_maxima = 3`, `@export forca_empurrao = 280`, `@export duracao_empurrao = 0.3`.
- Sinais: `vida_mudou(vida, vida_maxima)` e `morreu`.
- Dano: a HurtBox procura áreas do grupo `hitbox_inimigo` em `get_overlapping_areas()`. Após dano, fica 1 s invencível (semitransparente).
- Knockback: `empurrar(origem)` empurra o sertanejo para longe da HitBox da alma (~44 px). Durante `duracao_empurrao` o input é ignorado e a velocidade diminui com `move_toward`; usa `move_and_slide`, então respeita as colisões.
- Golpe: posiciona a HitBoxPa em `ultima_direcao * 16 + (0, -12)` e liga o shape por 0,2 s.
- Sprite: `sertanejo_andando.png`, folha 4×4 (linhas: baixo, esquerda, direita, cima), quadros de 25×48.

### AlmaPenada (`scenes/alma_penada.tscn`, script `scripts/alma_penada.gd`)
```
AlmaPenada (CharacterBody2D)  collision_layer 0 e mask 0: atravessa tudo
├── AnimatedSprite2D   "flutuar", 3 quadros, 6 FPS, scale 0.75, offset y -35
├── CollisionShape2D   círculo r8
├── HitBox (Area2D)    grupo "hitbox_inimigo", círculo r8, y -15
├── HurtBox (Area2D)   círculo r11, y -22
└── SomDano            AudioStreamPlayer2D
```
- Valores na cena: `velocidade = 60`, `raio_deteccao = 180`, `vida = 4` (todos `@export`).
- Persegue o jogador (grupo `player`) quando ele está a menos de `raio_deteccao`.
- Atingida pela pá: fica vermelha e parada por 1 s. Com vida 0, some (fica invisível, desliga a HitBox, espera o som terminar e dá `queue_free`).
- Regra de balanceamento: a alma é sempre mais lenta que o jogador (60 < 80).

### PontoEscavacao (`scenes/ponto_escavacao.tscn`, script `scripts/ponto_escavacao.gd`)
```
PontoEscavacao (Area2D)  grupo "ponto_escavacao"
├── Monte (Sprite2D)     monte_de_terra.png, hframes 2 (0 fechado, 1 cavado)
├── Botija (Sprite2D)    invisível até achar; filho PointLight2D "Brilho"
├── Particulas           CPUParticles2D one-shot, terra marrom
├── CollisionShape2D     círculo r18
├── SomCavar, SomBotija  AudioStreamPlayer2D
```
- `@export tem_botija` (o world sorteia). Sinal `cavado(tem_botija)`.
- Detecta o jogador com `body_entered`/`body_exited`; mostra/esconde dica via `get_tree().call_group("hud", ...)`.

### World (`scenes/world.tscn`, script `scripts/world.gd`), a cena do jogo
```
World (Node2D, y_sort)
├── Chao (TileMapLayer)        z_index -1; areia + terra com Terrains
├── Obstaculos (TileMapLayer)  y_sort; pedras grandes + borda de pedras (tile 3,11)
├── Player                     posição (320, 200)
├── CanvasModulate             cor #2b3358 (a noite)
├── AlmaPenada … AlmaPenada5   (600,250) (-120,250) (780,-60) (-260,380) (560,500)
├── Cenario (Node2D, y_sort)   casa de taipa, poço, 3 cercas, 5 mandacarus, 3 árvores secas, candeeiro da casa
├── Covas (Node2D, y_sort)     7 PontoEscavacao
├── HUD                        instância de ui/hud.tscn
└── Musica                     AudioStreamPlayer, autoplay, volume -2 dB
```
- `world.gd`: sorteia a botija com `pick_random()`, conecta os sinais, controla o tempo (`@export tempo_limite = 180`), troca para `ui/vitoria.tscn` ou `ui/derrota.tscn`. A música repete com `musica.finished.connect(musica.play)`.
- `jogo_ativo` impede eventos depois do fim (vitória, morte ou amanhecer).

### Interface (`ui/`)
- `hud.tscn` (CanvasLayer, grupo `hud`): corações (`coracao.png`, criados em código), `Covas: x/7`, `Amanhecer em m:ss` (vermelho nos últimos 30 s), dica embaixo. Funções: `atualizar_vida`, `atualizar_covas`, `atualizar_tempo`, `mostrar_dica`, `esconder_dica`.
- `menu.tscn` + `menu.gd`: Jogar/Sair, música, linha de créditos no rodapé.
- `vitoria.tscn` e `derrota.tscn` usam o mesmo `tela_final.gd` (Jogar de novo / Menu) e tocam um som com autoplay.

## Mapa

- Tiles de 16 px. A área jogável vai de **x -20 a 59** e **y -12 a 33** (em tiles), ou seja, 1280×736 px a partir de (-320, -192).
- A borda inteira tem pedras com colisão na camada Obstaculos.
- Se o tamanho do mapa mudar, os limites da Camera2D no Player precisam ser atualizados.

## TileSet (`assets/tilesets/tileset_sertao.tres`)

- Fonte: `tileset.png` (224×208), tiles 16×16.
- **Terrain Set 0, modo Match Corners**: terreno 0 = `areia`, terreno 1 = `terra`. 14 tiles marcados:
  - (2,6) tudo areia; (9,6) tudo terra (centro terra).
  - Bordas e cantos: (8,5) (9,5) (10,5) (8,6) (10,6) (8,7) (9,7) (10,7) (11,5) (12,5) (11,6) (12,6). Nesses, o centro é areia e os cantos seguem a transição.
- **Physics Layer 0**: colisão nas pedras (0,9) (1,9) (0,10) (1,10) (0,11) (1,11) (2,11) (3,11).
- Para pintar o chão: Tiles → areia lisa (2,6), sem o modo aleatório. Depois Terrenos → terra.

## Camadas de colisão

- Layer/mask 1: mundo (tiles, cenário) e corpo do jogador.
- A alma não tem layer nem mask (fantasma).
- As Area2D usam o padrão (layer 1, mask 1) e se identificam por **grupos**: `hitbox_inimigo`, `hitbox_jogador`.

## Áudio (todos CC0; detalhes em CREDITOS.txt)

| Arquivo | Uso | Origem |
|---|---|---|
| musica_noite.ogg | música de fundo | "Insistent", yd (OpenGameArt) |
| alma_dano.wav | alma atingida | "Ghost", Ogrebane (cortado em 1,3 s) |
| cavar.wav | escavação | "Digging Underground", Almitory (cortado em 1,8 s) |
| dano_jogador.wav | sertanejo atingido | RPG Sound Pack, artisticdude (bite-small2 + shade2) |
| golpe_pa.wav | golpe de pá | RPG Sound Pack (swing) |
| vitoria.wav | tela de vitória | RPG Sound Pack (magic1) |
| derrota.wav | tela de derrota | RPG Sound Pack (shade8) |
| botija.wav | botija encontrada | Kenney RPG Audio (handleCoins) |

## Arte

- Sprites do sertanejo, alma, botija, candeeiro, casa, poço, cerca, mandacaru, árvore e monte de terra: gerados com IA (Gemini e ChatGPT) a partir de prompts do autor, depois recortados, com fundo removido e reduzidos ao tamanho real em pixels.
- A IA foi usada somente na geração dessas imagens; o restante do jogo foi feito pelo autor.
- Tileset de deserto: PixelWorlds Desert, Gray Cat Games (itch.io).
- Paleta: azul-marinho, azul-petróleo, roxo escuro, marrom, bege, cinza; laranja/âmbar só em fontes de luz.

## Web / itch.io

- Preset "Web" em `export_presets.cfg`: sem suporte a threads (não precisa de SharedArrayBuffer), saída `index.html`.
- Para exportar: Projeto → Exportar → Web → Exportar Projeto (os modelos de exportação da 4.7.1 precisam estar instalados). Compacte **o conteúdo** da pasta em um .zip.
- No itch.io: Kind of project = HTML, marcar "This file will be played in the browser", viewport 1280×720, botão de tela cheia, No payments, Public.

## Próximos passos

- Ajustar o balanceamento, se necessário (`tempo_limite`, velocidade e raio da alma).
- Ideias para versões futuras: animação de cavar e de atacar do sertanejo, tela de pausa, alma acordando ao cavar cova vazia.
