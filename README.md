# Metroidvania Prototype - Fantasy Adventure

Un prototipo jugable de metroidvania desarrollado en Godot 4.5, con mecánicas clásicas del género, sistema de combate avanzado, variedad de enemigos y jefe final épico.

## 🎮 Controles

| Acción | Tecla |
|--------|-------|
| Mover izquierda | `A` o `←` |
| Mover derecha | `D` o `→` |
| Saltar | `Espacio` o `W` |
| **Ataque Ligero** | `J` o `Click izquierdo` |
| **Ataque Pesado** | `K` o `Click derecho` |

## ✨ Características Implementadas

### Sistema de Combate Avanzado
- ✅ **Sistema de Combos**: Encadena hasta 3 golpes ligeros
- ✅ **Ataque Pesado**: Presiona K o click derecho (40 daño, 1.5x knockback)
- ✅ **Ataque Aéreo**: Ataca mientras saltas (25 daño)
- ✅ **Knockback Dinámico**: Los enemigos retroceden al recibir golpes
- ✅ **Attack Buffering**: Inputs suaves incluso durante cooldowns

### Sistema de Jugador
- ✅ Movimiento fluido con aceleración
- ✅ Salto con física realista
- ✅ Doble salto (desbloqueable)
- ✅ Sistema de vida con muerte y respawn
- ✅ Animaciones (placeholders)

### Enemigos (4 Tipos)
1. **Enemigo Básico** (50 HP)
   - Patrulla, persigue, ataca cuerpo a cuerpo
   - Daño: 10 por golpe

2. **Enemigo Volador** (30 HP) ⭐ NUEVO
   - Sobrevuela y dispara proyectiles
   - Daño: 15 por proyectil
   - Se mueve en círculos alrededor del jugador

3. **Enemigo Tanque** (120 HP) ⭐ NUEVO
   - Lento pero resistente
   - Ataque de carga devastador
   - Daño: 25 por golpe
   - Resiste knockback (50%)

4. **Enemigo Arquero** (40 HP) ⭐ NUEVO
   - Mantiene distancia óptima
   - Dispara flechas con arco
   - Daño: 12 por flecha
   - Retrocede si te acercas demasiado

### Jefe Final: Forest Guardian ⭐ NUEVO
- **500 HP** con sistema de 3 fases
- **Fase 1** (500-350 HP): Ground Slam + Charge
- **Fase 2** (350-150 HP): Invoca minions + Proyectiles en todas direcciones
- **Fase 3** (150-0 HP): Modo Berserk - Ataques rápidos y agresivos

**5 Patrones de Ataque**:
1. **Ground Slam**: AOE que lanza al jugador al aire
2. **Charge**: Rush devastador hacia el jugador
3. **Summon Minions**: Invoca 2-3 enemigos básicos
4. **Projectile Spray**: Dispara en 8 direcciones
5. **Berserk Rush**: Ataques rápidos consecutivos (solo Fase 3)

### UI & Sistemas
- ✅ HUD con barra de vida
- ✅ **Barra de vida del jefe** (aparece durante batalla) ⭐ NUEVO
- ✅ **Indicador de fases del jefe** ⭐ NUEVO
- ✅ Cámara que sigue al jugador

## 🚀 Cómo Jugar

1. **Abre el proyecto en Godot 4.5+**
2. **Presiona F5** o el botón "Play" para ejecutar
3. **Nivel Principal**: Practica contra 5 enemigos diferentes
4. **Nivel del Jefe**: Accede a `scenes/levels/boss_arena.tscn` para la batalla épica

## 🎯 Consejos de Combate

- **Usa combos** para maximizar daño (3 golpes seguidos)
- **Ataque pesado** rompe defensas pero tiene cooldown largo
- **Ataque aéreo** es perfecto para enemigos voladores
- **Doble salto** te permite esquivar ataques del jefe
- **Contra el Tanque**: Evita su carga, ataca por los lados
- **Contra el Arquero**: Cierra distancia rápido
- **Contra el Jefe**: 
  - Fase 1: Esquiva el Ground Slam
  - Fase 2: Elimina minions rápido
  - Fase 3: ¡Mantén la calma, está en berserk!

## 📁 Estructura del Proyecto

```
proyecto-3p/
├── scripts/
│   ├── player/          # Controlador del jugador (combos, ataques)
│   ├── enemies/         # 5 tipos de enemigos + proyectiles
│   │   ├── basic_enemy.gd
│   │   ├── flying_enemy.gd
│   │   ├── tank_enemy.gd
│   │   ├── archer_enemy.gd
│   │   ├── boss_forest_guardian.gd
│   │   └── projectile.gd
│   ├── systems/         # Sistemas globales
│   ├── items/           # Coleccionables
│   └── ui/              # HUD + Boss Health Bar
├── scenes/
│   ├── player/
│   ├── enemies/         # 5 escenas de enemigos
│   ├── levels/          
│   │   ├── main_level.tscn
│   │   └── boss_arena.tscn
│   ├── items/
│   └── ui/
│       ├── hud.tscn
│       └── boss_health_bar.tscn
└── assets/
```

## 🎯 Mecánicas Pendientes (Expansión Futura)

- [ ] Más tipos de enemigos
- [ ] Dash aéreo
- [ ] Wall jump
- [ ] Sistema de mapa
- [ ] Checkpoints
- [ ] Más niveles interconectados
- [ ] Boss fights
- [ ] Música y efectos de sonido
- [ ] Arte y animaciones personalizadas
- [ ] Menú de pausa
- [ ] Sistema de guardado persistente

## 🛠️ Tecnologías

- **Motor:** Godot 4.5
- **Lenguaje:** GDScript
- **Plataforma:** PC (Linux, Windows, macOS)

## 📝 Notas de Desarrollo

Este prototipo fue diseñado con un enfoque en **código primero**, donde toda la lógica del juego está en scripts GDScript. Las escenas (.tscn) fueron generadas programáticamente para mantener todo bajo control de versiones.

El diseño permite fácil expansión:
- Nuevos enemigos solo requieren heredar del script base
- Power-ups se agregan mediante enum
- Niveles se pueden diseñar visualmente en el editor

## 👤 Autor

Desarrollado como proyecto académico - Tercer Parcial
Videojuegos - OCT25-MAR26

---

**¡Disfruta explorando este mundo de fantasía!** 🏰⚔️
