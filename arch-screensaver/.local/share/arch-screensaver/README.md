# Arch TTE screensaver

This package contains the block-character Arch Linux mark and launchers. TTE
chooses a random effect each cycle, similar to Omarchy. Both fullscreen
terminals share a seed and start barrier, so the monitors play the same effect
in sync. The launcher hides the cursor while they run and ignores Hypridle's
startup-generated resume event briefly; actual input still dismisses the saver.

```sh
~/.local/share/arch-screensaver/preview.sh
```

Press **Ctrl-C** to stop. Add `--once` to play a single random effect. Effects
repeat on a centered full-terminal canvas, in monochrome.

Keyboard input in a saver terminal and pointer movement dismiss all screensaver
terminals. `hypridle`'s resume action is kept as a fallback and also handles
other input such as clicks.

Install TTE separately (for example, `pipx install terminaltexteffects`); its
environment is machine-local and should not be committed. The `hypr` Stow
package contains the `hypridle` listener that launches this preview.

The Arch Linux mark is a registered trademark of the Arch Linux community.
