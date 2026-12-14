#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NIXOS_DIR="${NIXOS_DIR:-/etc/nixos}"
CONFIG_FILE="$NIXOS_DIR/configuration.nix"
JSON_FILE="$NIXOS_DIR/packages.json"

if [ ! -f "$SCRIPT_DIR/packages.nix" ] || [ ! -f "$SCRIPT_DIR/pkg.sh" ]; then
  echo "Erro: execute este script a partir do diretório do repositório nixos-pkg." >&2
  exit 1
fi

if [ ! -f "$CONFIG_FILE" ]; then
  echo "Erro: $CONFIG_FILE não encontrado. Defina NIXOS_DIR se sua configuração estiver em outro caminho." >&2
  exit 1
fi

echo "-> Instalando módulo packages.nix em $NIXOS_DIR..."
sudo install -m 644 "$SCRIPT_DIR/packages.nix" "$NIXOS_DIR/packages.nix"

if [ -s "$JSON_FILE" ]; then
  echo "-> $JSON_FILE já existe e não está vazio. Mantendo dados atuais."
else
  echo "-> Criando estrutura inicial em $JSON_FILE..."
  printf '{\n  "packages": [],\n  "fonts": []\n}\n' | sudo tee "$JSON_FILE" >/dev/null
  sudo chmod 644 "$JSON_FILE"
fi

if grep -q "packages\.nix" "$CONFIG_FILE"; then
  echo "-> ./packages.nix já está registrado em $CONFIG_FILE."
else
  echo "-> Criando backup em $CONFIG_FILE.bak e adicionando ./packages.nix ao imports..."
  sudo cp "$CONFIG_FILE" "$CONFIG_FILE.bak"
  if grep -q "hardware-configuration\.nix" "$CONFIG_FILE"; then
    sudo sed -i 's|\./hardware-configuration\.nix|&\n      ./packages.nix|' "$CONFIG_FILE"
  else
    sudo sed -i '0,/\[/s|\[|[\n      ./packages.nix|' "$CONFIG_FILE"
  fi
fi

install_rc() {
  local rc_file="$1"
  if [ -f "$rc_file" ]; then
    sed -i '/# nixos-pkg-start/,/# nixos-pkg-end/d' "$rc_file"
    echo "-> Configurando função pkg em $rc_file..."
    {
      echo ""
      echo "# nixos-pkg-start"
      cat "$SCRIPT_DIR/pkg.sh"
      echo "# nixos-pkg-end"
    } >> "$rc_file"
  fi
}

[ -f "$HOME/.bashrc" ] || touch "$HOME/.bashrc"
install_rc "$HOME/.bashrc"
install_rc "$HOME/.zshrc"

echo ""
echo "Instalação concluída. Recarregue o shell e aplique a configuração:"
echo "  source ~/.bashrc"
echo "  sudo nixos-rebuild switch   # ou: nh os switch"
