# UniCAS (Canyon Lake Labs)

> **Archived — UniCAS 1.0.** This is the original UniCAS source, the predecessor
> of FreeCAS. It is preserved on the `old` branch of this repository for
> reference and is licensed under the Canyon Lake Labs License 2.0 (see
> `LICENSE`).
>
> The `main` branch of this repository is the FreeDOS-based FreeCAS base and is
> GPLv2 — a different work, under a different license. This branch is CLL-2.0.
> It is not open source. Do not publish modified versions.
>
> Active software: <https://github.com/Canyon-Lake-Labs/FreeCAS-Software>

A DOS-inspired environment written in Python/Tk, served over VNC/noVNC.
It is a virtualized environment, NOT a bootable operating system and not a real DOS.

## Run
    docker build -t unicas .
    docker run -d --name unicas --cap-drop ALL --security-opt no-new-privileges \
      -p 127.0.0.1:6080:6080 \
      -v ~/unicas/drive:/drive -v ~/unicas/drive_d:/drive_d -v ~/unicas/drive_e:/drive_e \
      -e UNICAS_ROOT_D=/drive_d -e UNICAS_ROOT_E=/drive_e unicas

## Use
- Shell prompt `C:\UNICAS>`; drives C:, D:, E:. Type `HELP`.
- `DESK98` starts the Win98-style desktop (themes in Control Panel); `CAS` starts the Windows 3.1-style desktop.
- `TUI` (or `FCSHELL`) starts the text-mode GUI: a two-pane file manager with viewer, editor, command line and F-key menu (curses; needs a terminal). Keys: Tab, Enter, Backspace, F1 Help, F2 Cmd, F3 View, F4 Edit, F5 Copy, F6 Move, F7 MkDir, F8 Del, F9 Menu, F10 Quit.
- FCL language: `FCLRUN`, `FCLBUILD`, `FCLDEBUG`, FCL IDE app. Packages: `FCPACK BUILD|INSTALL|REMOVE|LIST`.
- Sample project: `sdk/sample`. Tests: `python3 -m unittest discover -s tests`.

## Limitations (honest list)
- Permissions are policy checked by UniCAS commands/apps only; `>` redirection and user Python/FCL code are not checked. Not a security boundary.
- User plugins (`C:\CAS\APPS`, `C:\CAS\DESKTOPS`) run unsandboxed Python.
- PING is a TCP-connect ping; TRACERT is unsupported (no raw sockets).
- Paint saves PostScript, not PNG. FCL IDE breakpoints log variables; they do not pause execution.
- No VNC password is set: put Cloudflare Access (or a VNC password) in front of the public site.
- Licence: Canyon Lake Labs License 2.0 (see LICENSE). Tab completion in the shell is not implemented.
