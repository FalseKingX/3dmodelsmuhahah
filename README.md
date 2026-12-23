# Pokémon data packages

Each file in pokemon/ contains one form with its skinned mesh, normal and shiny RGBA atlases (512 × 512) and seven animation tracks. Each .dat works independently. catalog.json maps lowercase names to case-sensitive paths, byte counts, SHA-256 checksums, shiny differences and fallback details. Use these individual files in a repository. The ZIP is for local transport.

## Reading a file

PokemonReader.luau is a ModuleScript for the existing custom Pokémon viewer format. Supply the raw bytes of a trusted .dat as a Luau string. No hosting URL or network code is included.

```lua
local parse = require(script.Parent.PokemonReader)
local entry = parse(body)
local meshData = entry.read("Mesh")
local textureData = entry.read("Shiny")
local clipData = entry.read("Walk")
```

entry.compressed(key) returns a Zstandard buffer for forwarding without decompression. entry.read(key) decompresses the selected block. The existing viewer needs a server adapter to fetch a file, cache it and return the requested block. The .dat files are custom data and cannot be imported as standalone Roblox models. The playback clips already include fallback motion. Skip the old client's procedural fallback step when decoding them.

## Format

PKM1 uses a 60-byte header followed by consecutive Zstandard frames. The header starts with four ASCII bytes PKM1, one little-endian uint32 flags field, and thirteen little-endian uint32 byte lengths. The blocks in order are Mesh, Normal, Shiny, Idle, Walk, Run, Attack, Cry, Faint, Hit, SourceIdle, SourceWalk, SourceRun. The last three are optional and have zero length when absent. Flag bits 0 through 6 indicate fallback motion in clip order. Bit 7 means identical atlases.

The 27 missing or incompatible clips use generated motion. Four additional tracks with no movement retain the supplied static clips in the optional source blocks and have generated motion in their playback slots. Thirteen forms have identical normal and shiny atlases. No recoloring was applied.
