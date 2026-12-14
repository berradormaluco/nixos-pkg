pkg() {
  local nixos_dir="${NIXOS_DIR:-/etc/nixos}"
  local json_file="$nixos_dir/packages.json"
  local cmd="${1:-}"
  shift || true

  _jq() {
    if command -v jq >/dev/null 2>&1; then
      jq "$@"
    else
      nix --extra-experimental-features "nix-command flakes" run nixpkgs#jq -- "$@"
    fi
  }

  _ensure_json() {
    if [ ! -s "$json_file" ]; then
      printf '{\n  "packages": [],\n  "fonts": []\n}\n' | sudo tee "$json_file" >/dev/null
      sudo chmod 644 "$json_file"
    fi
  }

  _update_json() {
    local filter="$1"
    shift
    _ensure_json
    local tmp
    tmp="$(mktemp)"
    if _jq "$filter" "$json_file" --args "$@" > "$tmp" && _jq empty "$tmp" 2>/dev/null; then
      sudo install -m 644 "$tmp" "$json_file"
      rm -f "$tmp"
    else
      rm -f "$tmp"
      echo "Erro: falha ao processar $json_file. Nenhuma alteração foi feita." >&2
      return 1
    fi
  }

  _rebuild() {
    if command -v nh >/dev/null 2>&1; then
      nh os switch "$nixos_dir"
    else
      sudo nixos-rebuild switch
    fi
  }

  case "$cmd" in
    add)
      [ $# -eq 0 ] && echo "Uso: pkg add <pacote...>" && return 1
      _update_json '.packages = ((.packages // []) + $ARGS.positional | unique)' "$@" && _rebuild
      ;;
    font)
      [ $# -eq 0 ] && echo "Uso: pkg font <fonte...>" && return 1
      _update_json '.fonts = ((.fonts // []) + $ARGS.positional | unique)' "$@" && _rebuild
      ;;
    rm)
      [ $# -eq 0 ] && echo "Uso: pkg rm <pacote_ou_fonte...>" && return 1
      _update_json '
        .packages = ((.packages // []) - $ARGS.positional) |
        .fonts = ((.fonts // []) - $ARGS.positional)
      ' "$@" && _rebuild
      ;;
    list)
      _ensure_json
      echo "=== Pacotes ($json_file) ==="
      _jq -r '(.packages // [])[]' "$json_file"
      echo "=== Fontes ($json_file) ==="
      _jq -r '(.fonts // [])[]' "$json_file"
      ;;
    *)
      echo "Uso: pkg {add|font|rm|list} [nome...]"
      return 1
      ;;
  esac
}
