# 👯 duplicados-mac

![prueba en macOS](https://github.com/henocgreen/duplicados-mac/actions/workflows/probar.yml/badge.svg)

**Encuentra archivos repetidos en tu Mac**: el mismo video descargado tres veces, `foto (1).jpg`, `tarea final final.pdf`… aunque tengan otro nombre.

Compara el **contenido real** de cada archivo (huella SHA-1), no solo el nombre, así que nunca confunde dos archivos distintos. De cada grupo conserva el de nombre más corto y te muestra las copias que sobran.

> **English:** A zsh script that finds byte-identical duplicate files (by size, then SHA-1) in any folder, keeps the cleanest name, and optionally moves the extra copies to a reversible quarantine folder. Skips Photos, iMovie, Final Cut and Music libraries and app bundles.

```text
🔎 Buscando duplicados en ~/Downloads (archivos de 1 MB o más)…

  Grupo 1 · 1.2 GB cada uno
    ✅ se queda: ~/Downloads/clase-anatomia.mp4
    ♻️  copia:    ~/Downloads/clase-anatomia (1).mp4
    ♻️  copia:    ~/Downloads/Videos/clase-anatomia.mp4

Grupos de archivos repetidos: 14. 25 copias extra que ocupan 5.1 GB.
```

## 🚀 Cómo usarlo

Abre la app **Terminal** (Cmd + Espacio, escribe "Terminal") y pega:

```bash
git clone https://github.com/henocgreen/duplicados-mac.git
cd duplicados-mac
zsh duplicados.sh
```

¿No tienes `git`? En esta página pulsa **Code › Download ZIP**, descomprímelo y luego:

```bash
cd ~/Downloads/duplicados-mac-main
zsh duplicados.sh
```

### Opciones

| Comando | Qué hace |
|---------|----------|
| `zsh duplicados.sh` | Revisa `~/Downloads`, solo muestra |
| `zsh duplicados.sh ~/Documents` | Revisa otra carpeta, con subcarpetas |
| `zsh duplicados.sh ~/Downloads --min 50` | Solo archivos de 50 MB o más (por defecto 1) |
| `zsh duplicados.sh ~/Downloads --aplicar` | Mueve las copias extra a `~/Cuarentena-Mac` |
| `zsh deshacer.sh ~/Cuarentena-Mac/duplicados-FECHA` | Regresa todo como estaba |

**No entra** a bibliotecas de Fotos, iMovie, Final Cut o Música, ni a apps, porque ahí las copias son a propósito.

## 🛡️ Seguro por diseño

- **Primero solo muestra.** Sin `--aplicar` no cambia nada.
- **Nada se borra.** Lo que se mueve va a `~/Cuarentena-Mac/`; tú decides cuándo mandarlo a la Papelera.
- **Todo se deshace** con `./deshacer.sh`, que regresa cada cosa a su lugar sin sobrescribir nada.
- **Código corto y legible**, comentado en español: léelo antes de correrlo.
- **Sin instalar nada**, sin permisos de administrador y sin conexión a internet.

## 🧰 Más herramientas para tu Mac

| Repo | Qué hace |
|------|----------|
| [limpia-cache-mac](https://github.com/henocgreen/limpia-cache-mac) | 🧹 Libera gigas de caché sin miedo |
| [memoria-mac](https://github.com/henocgreen/memoria-mac) | 🧠 ¿Por qué va lenta mi Mac? |
| [duplicados-mac](https://github.com/henocgreen/duplicados-mac) | 👯 Encuentra archivos repetidos |
| [ordena-escritorio-mac](https://github.com/henocgreen/ordena-escritorio-mac) | 🗂️ Escritorio ordenado en un comando |
| [mejora-tu-mac](https://github.com/henocgreen/mejora-tu-mac) | 🩺 Diagnóstico completo y reglas para agentes de IA |

Funciona en macOS 13 o más nuevo, con chip Apple (M1, M2, M3, M4…) o Intel.

## 📄 Licencia

[MIT](LICENSE): úsalo, cámbialo y compártelo.
