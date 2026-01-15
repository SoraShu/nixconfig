PWD := `pwd`
USER := `whoami`
HOSTNAME := `hostname`

export NH_HOME_FLAKE := PWD
export NH_DARWIN_FLAKE := PWD

# show available commands
default:
    @just --list --unsorted

# generate config.toml
config:
    @echo 'pwd = "{{PWD}}"' > config.toml
    @echo 'username = "{{USER}}"' >> config.toml
    @echo 'hostname = "{{HOSTNAME}}"' >> config.toml
    @cat config.toml

# home-manager switch commands, BACKUP=1 to enable backup
home-switch *ARGS:
    nh home switch {{ARGS}}

# nix-darwin switch commands, BACKUP=1 to enable backup
darwin-switch *ARGS:
    nh darwin switch {{ARGS}}
    
# read home-manager news
home-news:
    home-manager news -f flake.nix --flake .#{{USER}}@{{HOSTNAME}}
