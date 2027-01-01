# FORKEXTRACTOR

MayuuniX module and repository harvesting tool.

## Commands

    --gui                Launch GUI (SDL2 + SDL2_ttf)
    --scan               Scan Downloads
    --harvest            Full harvest (debs + libs + pip + tars + deps)
    --repo-build         Build repo index
    --repo-stats         Repo statistics
    --list <category>    List store
    --search <query>     Search store
    --clean              Clean store
    --export             Export store
    --stats              Statistics

## Notes

Reads from ~/Downloads and the working directory.
Writes to forkstore/, forkrepo/ next to the working directory.
Does not install or execute harvested files.

## Build

Source is not currently available. Binary installed at
/usr/local/bin/forkextractor.

## Version

2.0.1
