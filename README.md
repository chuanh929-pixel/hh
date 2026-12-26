# ASX Pikafish for Ziga iOS

Experimental build scaffold for embedding the official Pikafish Xiangqi engine into a Ziga iOS IPA.

## Repository contents
- `ASXPikafishBridge.mm`: Objective-C++ UCI bridge
- `asx_pikafish_native_adapter.js`: Cocos2d-JS native adapter
- `asx_pikafish_overlay.js`: analysis overlay and board-to-FEN adapter
- `build_ios_framework.sh`: arm64 iOS framework builder
- `patch_ipa.py`: framework and JavaScript injection into the IPA
- `.github/workflows/build-ziga-ios.yml`: manually triggered macOS build

## Run the build
1. Open the repository's **Actions** tab.
2. Select **Build Ziga + Pikafish iOS**.
3. Choose **Run workflow**.
4. Paste a publicly downloadable Google Drive share URL for the original Ziga IPA into `ipa_url`.
5. Run the workflow and download the `Ziga-Pikafish-unsigned` artifact if the job succeeds.

The resulting IPA is unsigned and must be signed using your own authorized sideloading workflow.

## Important status
This source has **not yet produced a verified working IPA**. The GitHub Actions build and on-device behavior still need to be tested. In particular, native compilation, NNUE loading, engine UCI startup, board orientation/FEN mapping, and overlay lifecycle remain unverified. The patcher requires an IPA that is already legitimately decrypted (`cryptid=0`); it does not bypass FairPlay, licensing, or access controls.

Use this integration for offline analysis or authorized play.

## Upstream and license notes
- Pikafish: https://github.com/official-pikafish/Pikafish (GPL-3.0)
- insert_dylib: https://github.com/tyilo/insert_dylib (MIT)
- NNUE network terms are separate; review https://github.com/official-pikafish/Networks before redistribution.

If distributing a build containing Pikafish, comply with GPL-3.0, including applicable source and license notice requirements.
