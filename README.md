# Vitals Lite – Health, Hunger & Thirst for Godot 4

<p align="center"><img src="screenshots/cover.png" width="420" alt="Vitals Lite"></p>

Free, MIT-licensed survival needs for any character, in 2D or 3D.
Add one node and your player gets hungry, thirsty and hurt.

**Want more?** The full **Vitals – Survival Needs Kit** adds stamina,
temperature, your own custom vitals (sanity, oxygen...), status effects
(Starving, Freezing, Exhausted, Well Fed...), food that heals over time,
climate zones (snow, desert, campfire), sprint and gear modifiers, a ready
HUD and save/load:
**https://kodogeek.itch.io/vitals-survival-kit**

![Vitals Lite vs Vitals full](screenshots/lite-vs-full.png)

## Features
- Health, Hunger and Thirst, each with its own maximum and speed.
  Turn hunger or thirst off if you only need one.
- Hunger and thirst drain over time. While one is empty, the character
  loses health. While both are fine, health slowly regenerates.
- Food, drinks and medicine as `VitalsLiteFood` resources
  (4 examples included: bread, water, apple, medkit).
- `damage()`, `heal()`, death and `revive()`.
- `paused` for menus and cutscenes, `invulnerable` for testing.
- Signals: `vital_changed`, `vital_depleted`, `consumed`, `died`, `revived`.
- Pure GDScript, no autoloads, no dependencies. Godot 4.4+ (tested on
  4.4.1 and 4.7.2).

## Screenshots

![Hunger](screenshots/01-hungry.png)
![Thirst empty](screenshots/02-dehydrated.png)
![Died](screenshots/03-died.png)

## Quick start
1. Copy `addons/vitals_lite` into your project (or install it from the
   Asset Library) and enable it in Project Settings > Plugins.
2. Add a `VitalsLite` node as a child of your player.
3. Tune the numbers in the Inspector.
4. Use it from code:

```gdscript
@onready var vitals: VitalsLite = $VitalsLite

func _ready() -> void:
	vitals.died.connect(_on_died)
	vitals.vital_changed.connect(func(id, value, max_value):
		print(id, ": ", value, " / ", max_value))

func eat(food: VitalsLiteFood) -> void:
	vitals.consume(food)

func hit(amount: float) -> void:
	vitals.damage(amount)
```

Read values with `get_value(&"hunger")`, `get_max(&"hunger")` and
`get_percent(&"hunger")` (0.0 to 1.0), for example to fill a ProgressBar.

## Demo
Open the project and press F5. WASD or arrows move, T fast-forwards,
K takes 10 damage, R revives. The bars in the demo are plain demo code;
the full version ships a ready, themeable HUD.

## Tests
```
godot --headless --path . -s tests/test_vitals_lite.gd
godot --headless --path . -s tests/test_demo.gd
```

## Upgrading to the full Vitals
Both addons can live in the same project (different folders and class
names), so you can move over at your own pace. The full version uses the
same vital ids (`&"health"`, `&"hunger"`, `&"thirst"`) and similar calls
(`get_value`, `change`, `fill`, `consume`, `revive`).

## License
MIT. Use it in any game, free or commercial. See LICENSE.md.

---

# Vitals Lite (Português)

Vida, Fome e Sede grátis (licença MIT) pra qualquer personagem no Godot 4,
em 2D ou 3D.

1. Copie `addons/vitals_lite` pro seu projeto e ative em
   Configurações do Projeto > Plugins.
2. Adicione um nó `VitalsLite` como filho do jogador.
3. Ajuste os números no Inspetor.

Fome e sede caem com o tempo. Quando uma delas zera, o personagem perde
vida; com as duas em dia, a vida se recupera devagar. Comidas e bebidas são
recursos `VitalsLiteFood` usados com `vitals.consume(comida)`.

A versão completa (Energia, Temperatura, vitais próprios, efeitos de status,
zonas de clima, HUD pronto e save/load) está em
https://kodogeek.itch.io/vitals-survival-kit
