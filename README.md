# nixos-pkg

Gerenciador declarativo em JSON (`packages.json`) para pacotes e fontes no NixOS sem precisar editar arquivos `.nix` manualmente a cada instalação.

## Instalação

```bash
git clone [https://github.com/berradormaluco/nixos-pkg.git](https://github.com/berradormaluco/nixos-pkg.git)
cd nixos-pkg
./install.sh
source ~/.bashrc
```

O `install.sh` executa automaticamente:
1. Instala `packages.nix` em `/etc/nixos/` e cria `/etc/nixos/packages.json` com a estrutura inicial `{"packages": [], "fonts": []}` (preservando o arquivo caso já exista).
2. Faz backup do `configuration.nix` (`configuration.nix.bak`) e adiciona `./packages.nix` em `imports`.
3. Registra a função `pkg` no `~/.bashrc` (e no `~/.zshrc`, se existir).

> Caso sua configuração do NixOS fique fora de `/etc/nixos`, defina `export NIXOS_DIR="$HOME/seu-diretorio"` antes de rodar `./install.sh` e no seu shell.

## Uso

```bash
pkg add ripgrep fd            # Adiciona pacotes ao packages.json e aplica
pkg font nerd-fonts.fira-code # Adiciona fontes ao packages.json e aplica
pkg rm ripgrep                # Remove pacotes ou fontes do packages.json e aplica
pkg list                      # Lista pacotes e fontes cadastrados
```

## Estrutura gerada em `/etc/nixos/packages.json`

```json
{
  "packages": [
    "fd",
    "ripgrep"
  ],
  "fonts": [
    "nerd-fonts.fira-code"
  ]
}
```
