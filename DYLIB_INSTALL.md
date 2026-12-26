# ASX Pikafish iOS — engine + in-game menu package

This workflow artifact is a combined integration package, not a bare engine-only dylib.

## Package contents

- `libASXPikafish.dylib`: arm64 iOS Pikafish engine and Objective-C bridge.
- `pikafish.nnue`: neural network required by the engine.
- `asx_pikafish_native_adapter.js`: Cocos JSB adapter that sends UCI commands to the native bridge.
- `asx_pikafish_overlay.js`: in-game ASX HUD/menu with Analyze, Depth, MultiPV, best move, and three PV lines.
- Pikafish license and authorship files.

## Build

1. Open the repository's Actions tab.
2. Select **Build Pikafish iOS dylib**.
3. Run workflow on `main`.
4. Download artifact **ASX-Pikafish-iOS-dylib** after a successful run.

## Important: how the menu appears

The menu is implemented in the bundled Cocos JavaScript overlay, not drawn by the dylib itself. A dylib alone cannot create this Ziga-specific Cocos HUD without being connected to the game's JS layer.

For the menu to appear in Ziga, the authorized app integration must:
1. Place `libASXPikafish.dylib` in `Ziga.app/Frameworks/`.
2. Place `pikafish.nnue` in the app bundle root.
3. Add the dylib load command and framework rpath to the main executable.
4. Append both JS files to the correct game script (the current scaffold expects `src/game.js`).
5. Re-sign the modified app and embedded dylib with a valid signing identity.

Only modify an app binary you own or are authorized to modify. The original executable must be legitimately decrypted; this project does not remove FairPlay encryption or bypass app licensing.

A successful compile does not prove this Ziga build loads the dylib, that the JS bridge is compatible, or that the NNUE loads at runtime. Test on a device after signing.
