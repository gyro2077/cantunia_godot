# Solución de Problemas - Metroidvania Prototype

## ✅ Problema Resuelto: "Debugging process stopped"

### Causa del Problem
Las escenas `.tscn` tenían referencias incorrectas a recursos externos (ExtResource), específicamente al archivo `icon.svg`. Godot no podía cargar las escenas correctamente.

### Solución Aplicada
1. **Reformateamos todas las escenas** con referencias correctas a recursos
2. **Corregimos los contadores `load_steps`** para que coincidan con el número real de recursos
3. **Agregamos el UID correcto** para el icono: `uid://cjrjucsjhdnw4`

### Archivos Corregidos
- ✅ `scenes/player/player.tscn`
- ✅ `scenes/enemies/basic_enemy.tscn`
- ✅ `scenes/items/power_up.tscn`
- ✅ `scenes/ui/hud.tscn`
- ✅ `scenes/levels/main_level.tscn`

## 🎮 Cómo Jugar Ahora

### Opción 1: Desde el Editor de Godot (Recomendado)
1. En Godot, **cierra el proyecto** si está abierto
2. **Reabre el proyecto** (para que recargue los archivos)
3. Presiona **F5** o el botón **Play** (▶️)
4. ¡Deberías ver el juego corriendo!

### Opción 2: Recargar Archivos
1. En el editor de Godot, ve a: `Scene → Reload Saved Scene`
2. O presiona **Ctrl + R** para recargar
3. Intenta ejecutar de nuevo con **F5**

## 🔍 Verificación Rápida

### Checklist de Archivos
```bash
# Verifica que todos los archivos existan
ls -la scenes/player/player.tscn
ls -la scenes/enemies/basic_enemy.tscn
ls -la scenes/levels/main_level.tscn
```

### Escena Principal Configurada
En `project.godot` debe aparecer:
```ini
run/main_scene="res://scenes/levels/main_level.tscn"
```

## 🐛 Si Aún Hay Problemas

### Error: "Failed to load resource"
**Solución**: Recarga el proyecto en Godot (cerrar y abrir)

### Error: "Script compilation failed"
**Verifica**: Que todos los archivos `.gd` en `scripts/` existan
```bash
find scripts -name "*.gd" -type f
```

### Error: "Scene file is corrupt"
**Solución**: Abre la escena manualmente en Godot:
1. Ve a `FileSystem` tab
2. Haz doble clic en `scenes/levels/main_level.tscn`
3. Si abre correctamente, ya está arreglado

### El juego corre pero no veo nada
**Verifica**:
- Que la cámara esté activa (debe tener el ícono de "Current" en el editor)
- Que el jugador esté en posición (200, 300)
- Que haya plataformas en el nivel

## 📊 Estado del Proyecto

| Componente | Estado | Verificación |
|-----------|--------|--------------|
| Scripts GDScript | ✅ OK | 6 archivos, 425 líneas |
| Escenas principales | ✅ CORREGIDAS | 5 archivos .tscn |
| Configuración proyecto | ✅ OK | Input maps configurados |
| Escena de inicio | ✅ OK | main_level.tscn |

## 🎯 Controles Confirmados

```
A / ← : Mover izquierda
D / → : Mover derecha
Espacio / W : Saltar
J / Click : Atacar
```

---

**Última actualización**: Se corrigieron todas las referencias de recursos en las escenas. El juego debería funcionar correctamente ahora.
