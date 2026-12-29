# PowerPoint adapter for the S12 and S13 production release

This adapter requires the paired core commit 893a4be72130e23ab5ac2d1dd945f2260aecbc3d. Keep these two checkouts next to one another. Use Git and Python 3.12 or newer from a new working directory.

    git clone --branch v1.0.0 --depth 1 https://github.com/Khazix0616/visual-reverse-engineering.git core
    git clone --branch v1.0.0 --depth 1 https://github.com/Khazix0616/ppt-production-workbench.git PowerPoint
    cd PowerPoint
    git -C ../core rev-parse HEAD
    python ../core/preview_cli.py doctor
    python ../core/preview_cli.py fetch fabric --target ../core/assets
    python ../core/preview_cli.py fetch light-stills --target ../core/assets

Use [the visual catalog](https://github.com/Khazix0616/visual-reverse-engineering/tree/893a4be72130e23ab5ac2d1dd945f2260aecbc3d/examples) to select a registered ID. The adapter rejects a mismatched core. To restore offline, add --offline followed by a folder containing the original named ZIP files to each fetch command.

本次只更新既有预览范围。安装前请核对核心提交和资产摘要。实际播放仍有掉帧风险。完整协议、历史项目及第三方素材未随附。

## Run the test

Requires Windows, PowerShell 7 and desktop PowerPoint. The two-page test uses editable titles, a click reveal, embedded S12 fabric and S13 gold lighting. Choose a new output filename in a trusted writable directory. The check reopens the PPTX and exports two PNGs. Use PowerPoint to inspect the click sequence and editing behavior.

    pwsh -NoProfile -File ./Test-Background.ps1 -Core ../core -Assets ../core/assets -OutputPath ./lighting-test.pptx

This does not test a complete production deck, native 3D, Morph, hybrid video or other office suites.

## Rollback and rights

Retain the matching checkout pair, core.lock.json and verified downloads. Restore them together to roll back. Stop on integrity failure. Code is MIT. Original preview visuals by Khazix0616 use CC BY 4.0. Keep the linked notices and disclose changes.


## Production entrypoints

    python route.py --brief "S12 布面 完全可编辑" --asset s12-black
    python fabric_selection.py --variant black --mode static_cloth
    python fabric_selection.py --variant black --mode particle_animation

The route recommends a builder. Install the selected builder separately. Static cloth and independent particle overlays use distinct authorized members. Validate editing and playback on the actual target. WPS and zero-drop presentation remain unverified.
