# Build and inject the standalone Pikafish dylib

This produces an arm64 iOS dynamic library and its NNUE network separately from the Ziga IPA.

## Build

1. Open the repository's **Actions** tab.
2. Select **Build Pikafish iOS dylib**.
3. Choose **Run workflow** on branch `main`.
4. When the run succeeds, download artifact **ASX-Pikafish-iOS-dylib**.

The artifact contains:
- `libASXPikafish.dylib`
- `pikafish.nnue`
- `asx_pikafish_native_adapter.js`
- `asx_pikafish_overlay.js`
- Pikafish license and authorship files

## Integration outline (macOS)

Only modify an app binary you own or are authorized to modify. The original executable must be legitimately decrypted; this project does not remove FairPlay encryption or bypass app licensing.

1. Unpack the IPA and locate `Payload/Ziga.app`.
2. Create `Payload/Ziga.app/Frameworks` if it does not exist.
3. Copy `libASXPikafish.dylib` into `Ziga.app/Frameworks/`.
4. Copy `pikafish.nnue` into the root of `Ziga.app/` (same level as `Info.plist`).
5. Add `@executable_path/Frameworks` as an rpath to the main executable if it is not already present.
6. Add an `LC_LOAD_DYLIB` load command for `@rpath/libASXPikafish.dylib`.
7. Append the adapter and overlay JS to the appropriate Ziga Cocos game script. The current scaffold expects `src/game.js`.
8. Re-sign the embedded dylib and the app with your own valid signing identity, then package the IPA.

The bridge exposes the Objective-C class `ASXPikafishBridge` for Cocos reflection. The adapter expects the Cocos iOS `jsb.reflection` bridge to be available.

## Important status

The workflow builds an arm64 iOS dylib for iOS 15+. A successful compile does not prove that this particular Ziga build loads the library, that its JS bridge is compatible, or that the NNUE network loads at runtime. Test on a device after signing.
