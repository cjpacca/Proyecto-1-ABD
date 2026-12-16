"""Punto de entrada principal de la aplicación ArenaUCV — Diccionario de Datos.

Uso:
    python main.py
"""

from __future__ import annotations

import os
import sys

# Asegura que el directorio `arena_ucv` esté en sys.path sin importar desde dónde se ejecute
APP_DIR = os.path.dirname(os.path.abspath(__file__))
if APP_DIR not in sys.path:
    sys.path.insert(0, APP_DIR)

from ui.app import ArenaUCVApp


def main() -> None:
    app = ArenaUCVApp()
    app.mainloop()


if __name__ == "__main__":
    main()
