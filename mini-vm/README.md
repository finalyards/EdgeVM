# `mini-vm` (commercial humbug)

Follow the main `README` to set up the VM.


>**ON HOLD**
>
>The main member for this VM might be Podman 6. The author does not really need it, yet, so...

## A project specific VM

Contains:

- Docker Engine
- Rust + WASM
- Node.js

This is for developing a headless server software. Use it as an example of how a project / company specific VM could be structured.

It is for a *specific* commercial end project, unlike `edge-vm` and `docker-vm` which are intended to be more general.

>Note:
>
>You could easily just copy-paste the `mini-vm` folder to your own project, if you wish to maintain the VM alongside the code. Or perhaps in your own VM-specific repo.


## Updates

To keep your VM shiny:

|||
|---|---|
|`rustup` (Rust + Cargo)|`rustup update`|?|
|`npm`|`npm install -g npm`|✅|
