# ----------------------
# Pax recipes
# ----------------------

set dotenv-load := false
set export

justfile := justfile_directory() + "/.justfiles/pax.justfile"
package := "pydantic-ai-pax"

# list all available recipes
[private]
@default:
    just --justfile {{ justfile }} --list

# format this justfile
[private]
@fmt:
    just --justfile {{ justfile }} --fmt

# display Pax CLI help
@help:
    {{ package }} --help

# install the Pax CLI
@install:
    uv tool install {{ package }}

# uninstall the Pax CLI
@uninstall:
    uv tool uninstall {{ package }}

# upgrade the Pax CLI
@upgrade:
    uv tool upgrade {{ package }}

# display the Pax CLI version
@version:
    {{ package }} --version
