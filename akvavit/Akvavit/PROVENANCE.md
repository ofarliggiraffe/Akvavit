# What is ours and what is Madeira's

Akvavit's own app (this folder) is built from three kinds of code. Every file the
app compiles or bundles falls under exactly one heading below; `project.yml`
groups them the same way. Keep this list exact: a file moves from "Madeira's
Swift, to replace" to "Ours" only when our own version has replaced it.

Nothing of Madeira's is copied into this folder. Madeira's files are compiled
from where they are in the repository (`app/`, Madeira 0.3.2), unchanged except
for the hooks listed under "Our hooks in Madeira's files".

## Ours

Written for Akvavit. Where a file stands in for something of Madeira's, it says so.

| File | What it is |
|---|---|
| `project.yml` | The project. Its project-level build settings are the values Madeira's project sets, so Madeira's files compile the same way. |
| `App/AkvavitApp.swift` | The app's entry point (with the app delegate for the orientation lock). |
| `App/RootView.swift`, `App/TabColumn.swift`, `App/Theme.swift`, `App/LibraryView.swift`, `App/GetGamesView.swift`, `App/GameGrid.swift`, `App/CoverView.swift`, `App/GamePopup.swift`, `App/GameInfoFace.swift`, `App/GameSettingsFace.swift`, `App/Play.swift`, `App/SetupView.swift`, `App/SteamSignInStep.swift`, `App/SignInCard.swift` | The interface, as the user designed it (the mockup canvas): tab column, theme, Library and Get games, the game popup with its flip and settings side, what Play does before a game starts (JIT, Valve's client files), setup (welcome, JIT, Steam sign-in, done), and the sign-in cards over Get games (Steam's page shared with setup; GOG's own page in a card, option A). |
| `App/Test/*` | **Temporary test screens**, only for checking AkvavitKit on the device. The real interface replaces all of them. |
| `Kit/Steam.swift` | Sign-in (on SwiftSteam's sign-in model), the account's games, its download work (the queue is `Downloads`), uninstall, Valve's client files. **For now it uses Madeira's `MadeiraDock.games` (installed games), `SteamRuntimeInstaller` (Valve's client files), and for uninstall `SteamInstallFiles.delete` and Dock's install ledger.** |
| `Kit/Games.swift` | One game list for the interface: installed games from the install records (offline; through Madeira's `MadeiraDock.games` and `SteamInstallFiles.sizeOnDisk`), the account's games from Steam and GOG, a disk cache. |
| `Kit/Downloads.swift` | One download queue for every store (moved out of `Kit/Steam.swift`): each download's state, cancel, uninstall, the background task's progress. |
| `Kit/GOGDownloader.swift`, `Kit/GOGInstalls.swift` | GOG downloads (chunks through GOG's signed links, checked by md5, written at their offsets, resumable) and GOG games on disk (records, uninstall). |
| `Kit/GOGStart.swift` | Starting a GOG game: the program from the game's own `goggame-<id>.info`, a start file that Windows' desktop runs. |
| `Kit/GOGAccount.swift`, `Kit/GOGCatalog.swift` | GOG: sign-in (GOG's page, then its token exchange; tokens in the Keychain), the account's games, product facts, covers, builds and their manifests. Written from GOG's endpoints as probed and the community's API notes; nothing copied from any GOG tool (Madeira has none). |
| `Kit/GameSettings.swift` | Each game's settings (x87, screen size, controls), kept in one file, and the start they make (`LaunchConfig`). |
| `Kit/Setup.swift` | Setup's state (done once, run again) and its JIT chain: pairing, the VPN, the check, each starting the next. |
| `Kit/SteamFacts.swift` | Release years (a product-info request of our own, read with SwiftSteam's `VDFParser`) and the account's playtime (our own `Player.GetOwnedGames` request and reply, written from the public message format with SwiftSteam's protobuf encoder and decoder). |
| `Kit/DownloadActivity.swift` | Downloads that go on in the background: one continued processing task (BackgroundTasks) for the download queue, whose progress iOS shows in a Live Activity. |
| `Kit/Covers.swift` | Covers from Steam's CDN: download, disk cache, downsampled decoding, memory cache. |
| `Kit/Session.swift` | Starting and watching a Windows session: `LaunchConfig` → environment, then the engine's start calls. **For now it uses Madeira's `StikJITHelper` for the JIT pool and the debugger detach.** |
| `Kit/DockStart.swift` | Starting a Steam game through Madeira Dock: the sign-in transfer, the game, the one-time installs, Dock's variables. Calls Dock's interface in `MadeiraDock.swift` and `DockInstallers.swift` (Madeira's, to replace); the steps follow what Dock expects. |
| `Kit/GameOverlay.swift` | A window above the game's picture for in-game interface: it takes every touch (a menu), or only those the interface claims (controls), and can switch between the two while it shows. |
| `Kit/ControlLayouts.swift`, `Kit/BuiltInLayouts.swift`, `Kit/ControlLayoutStore.swift`, `Kit/VirtualKeys.swift` | On-screen control layouts: the model (places measured from the safe area's edges, what each control sends), the four built-in layouts from the design canvas, the user's copies kept in one file, Windows' virtual keys and their names. Written from scratch; nothing of Madeira's controls. |
| `Kit/ControlsRuntime.swift`, `Kit/ControlsTrackpads.swift`, `Kit/ControlsSticks.swift` | Controls in play: which control each finger is on, press timing, Hold and Sticky, trackpads (mouse, aim, move), sticks, the on-screen controller (the engine's controller snapshot, player 1), what goes to the game (the engine's key and mouse calls). |
| `Kit/TextBridge.swift` | Typing into the game with the iPhone's keyboard (the engine's text call, with US keys). |
| `App/Controls/ControlFace.swift`, `App/Controls/ControlsOverlay.swift` | How controls look (one renderer for the game, the studio and the Controls tab), and the controls over a running game with the test menu above them. |
| `App/ControlsView.swift`, `App/Controls/ControlStudio.swift` | The Controls tab (built-in layouts and your copies, as cards with pictures of their controls, the haptics switch) and the controls studio (a layout at real size, Make a copy, the name, the layout's settings), as the user designed them. |
| `App/Controls/StudioModel.swift`, `App/Controls/StudioEditor.swift`, `App/Controls/NotchedSlider.swift` | Editing in the studio: selecting, moving and resizing controls, the centred grid and alignment lines, Mirror; the notched slider. |
| `App/Controls/StudioPanels.swift`, `App/Controls/KeyPicker.swift` | The studio's cards: the selected control's panel, "Add a control", and "Choose a key" (typed on the iPhone's keyboard, or special keys). |
| `Kit/StartProgress.swift` | What a game's start is doing, for the loading screen, and when the game is up (until then Windows' screen stays hidden). Reads Madeira Dock's report (`MadeiraDock.pollReport`), the one-time installs' result file (`DockInstallers.resultName`, parsed with `DockInstallScripts.results`) and the engine's window census (`winios_window_census`). Its rules are ours: the game is up when a window of a program in the game's own folder has drawn something. |
| `App/LoadingScreen.swift` | The loading screen as the user chose it on the canvas (option A: the cover beside a checklist), and the card for a window that may need an answer. |
| `Kit/Backup.swift` | What goes into the phone's backups, as the user chose: the settings in Library do, everything in Documents (Windows, games, saves, logs, the JIT dump) is marked `isExcludedFromBackup` at each start and when the app goes to the background. Ours. |
| `Kit/PerformanceMonitor.swift`, `App/PerformanceBar.swift` | The performance bar the user asked for (top left, switched on in Game settings): frames per second from the engine's frame count (`madeira_frame_count`), CPU from `getrusage`, GPU from the time iOS charges to the app's resource coalition (`proc_pidinfo`, `coalition_info_resource_usage`, looked up at run time). Ours. |
| `App/OrientationLock.swift` | Landscape only while the studio or a game's screen is up (the app delegate's orientation answer). |
| `Kit/GameSurface.swift` | The picture's place (the window-level Metal layer, layout) and touch as mouse (off when a control layout says so; a click lets sticky keys go). Follows two findings of Madeira's: the layer must not be in a SwiftUI-hosted view, and presents need the layer's display sync off. |
| `App/AppIcon.icon` (the app icon as an Icon Composer file, which iOS 26 and later uses: background, light and dark layers), `App/Assets.xcassets` (the same icon whole, as the fallback), `scripts/make-app-icon.swift` (draws the images) | The icon the user chose on the design canvas (option C, a controller filled with a wireframe grid). |
| `App/Info.plist`, `App/Akvavit.entitlements` | The app's keys and capabilities. |
| `Kit/AkvavitKit.swift` | `AkvavitEngine.start()`. |
| `Kit/JIT.swift` | AkvavitKit's JIT model. **For now it drives Madeira's JIT code** (`JITCoordinator`, `OnDevicePairing`, `StikJITHelper`); its public API is ours and stays when that code is replaced. |
| `Kit/JITRouteProbe.swift` | **Temporary experiment** (with `App/Test/JITRouteTestView.swift`): whether the debugger can reach the iPhone's developer services without the VPN. Ours; it calls Madeira's tunnel code (`madeira_rppairing_install_profile`) where it is. |
| `Kit/Engine/module.modulemap`, `Kit/Engine/MadeiraEngine.h` | Make Madeira's C interface (its bridging header) a module. |
| `Kit/MadeiraSupport/Shims.swift` | Stand-ins for the parts of Madeira's app that its compiled-in files refer to and Akvavit leaves out: external drives, its setup, load diagnostics, its log trail (the part that is uploaded), Steam friends, its library model, automatic runtimes, a game's own config lines and settings files, translations, and controller navigation in lists. They do nothing, except `DeviceLoadDiagnostics.thermalName` and `DockGameSession.isMicrosoftKey`, which answer as Madeira's do. These go when the files that need them are replaced. |
| `Kit/MadeiraSupport/EngineCallbacks.swift` | `winios_mouse_routing_enabled`, which Madeira's native code calls; the same rule as Madeira's (on unless `env.MADEIRA_MOUSE_ROUTING = 0`). |
| `scripts/embed-stikjit.sh`, `scripts/sign-bundled-dylibs.sh` | Build phases. They do the same jobs as the inline scripts in Madeira's project (StikJIT into Frameworks; the licence check and dylib signing). |
| `../App/AkvavitTunnel.swift` | Our JIT VPN, and our own LocalDevVPN fallback for copies without the Network Extensions capability (written from LocalDevVPN's URL handler; none of Madeira's LocalDevVPN code). |
| `../App/AkvavitSteamPoll.swift`, `AkvavitInstallScripts.swift`, `AkvavitInstallScriptExtras.swift`, `AkvavitSessionLogs.swift`, `AkvavitVCRuntime.swift` | Sign-in polling, rules for one-time installs, the scripts' "Copy Folders" and 32-bit MFC, called from our hooks in Madeira's files; and the pruning of session logs, called from `Kit/Session.swift`. They are written against Madeira's types (`MadeiraDock`, `LogStore`…) and change with them. |
| `../Tunnel/*` | The tunnel extension. |

## Third-party files (not Madeira's)

| File | What it is |
|---|---|
| `App/Fonts/Quicksand-Variable.ttf` | The Quicksand font, unchanged (Google Fonts' `ofl/quicksand/Quicksand[wght].ttf`, renamed). SIL Open Font License 1.1, Reserved Font Name "Quicksand". |
| `App/Fonts/Quicksand-OFL.txt` | Its licence. |
| `App/Assets.xcassets/StoreSteam.imageset/steam.svg`, `App/Assets.xcassets/StoreGOG.imageset/gog.svg` | The Steam and GOG logos, from Wikimedia Commons (`File:Steam icon logo.svg`, `File:GOG.com logo.svg`), public domain there (too simple for copyright) but trademarks of Valve and GOG; used only to show which store a game is from. Made one-colour for the app: Steam's disc with the piston cut out, GOG's square mark without the wordmark under it. |

## Madeira's components (kept; may be replaced later)

Used as they are, like Wine or FEX. Each is a unit with an interface we call.

| Component | Files |
|---|---|
| Native engine | The static libraries from `akvavit/scripts/build-native.sh`: Wine's unix side (`libntdll_unix`, `libwin32u_unix`, `libwineserver`), DXMT, FEX, FFmpeg, GnuTLS, `libmadeira_rppairing`. |
| Native glue | `app/Madeira/`: `JITAllocator.c`, `FEXBridge.mm`, `WineServerBridge.m`, `WineProcessBridge.m`, `wine_stubs.c`, `PrefixExtractor.c`, `IOSDisplayShim.m`, `DonorPool.m`, `MemoryHostTest.m`, `PadOutput.m`, `Winios/` (`Winios.m`, `WiniosGL.m`, `WiniosCursor.c`, `WiniosGamepad.c`, `MetalBackgroundGate.m`). Its interface: `Madeira-Bridging-Header.h` and the headers it includes. |
| Bundled files | `app/Madeira/`: the DLL farms (`aarch64-windows`, `arm64ec-windows`, `i386-windows`), `nls`, `compat`, `gl`, `vulkan`, `d3d12`, `x86_64-opengl`, `x86_64-vcruntime`, `i386-vcruntime`, `fonts-core`, `fonts-ja`, `fonts-arial`, `legal`, `licenses`, `prefix-template.tar.gz`, `cacert.pem`, `madeira-jit.js` (the debugger script). Wine Mono through `build/wine-mono/bundle.sh`. |
| JIT helper extension | `app/MadeiraJITHelper/` (with its message format, `app/Madeira/JITBuiltInMessages.swift`), StikJIT (`akvavit/vendor/StikJIT`, built from source). |
| SwiftSteam | `app/Madeira/SwiftSteam/` without `SteamSignInView.swift` (interface). |
| Madeira Dock | `madeira-dock/` (`dockhost.exe`, in the DLL farm). |

## Madeira's Swift, compiled in for now (to replace)

Madeira's own app logic, compiled so the first game runs sooner. Each is to be
replaced by our own code behind AkvavitKit's API.

| File | What it does for us now | Replaced by |
|---|---|---|
| `StikJITHelper.swift`, `JITSetup.swift` (`JITCoordinator`), `JITBuiltInHost.swift`, `JITNetwork.swift`, `JITPairing.swift`, `EntitlementChecker.swift`, `JITPoolMeter.swift` | Pairing, enabling JIT, the JIT pool request, signing checks | our JIT flow (`Kit/JIT.swift` behind the same API) |
| `MadeiraDock.swift`, `DockInstallers.swift`, `DockReset.swift` | Dock starts and one-time installs | our Dock launcher |
| `LogStore.swift`, `LogTail.swift`, `LogSummary.swift`, `LogPattern.swift` | The log | our logging |
| `MadeiraConfig.swift` | `madeira.cfg` | our settings |
| `SteamKeyValues.swift`, `SteamInstall.swift`, `SteamRuntime.swift`, `ExternalStorage.swift` | Steam file formats and paths, Valve's client files (SwiftSteam needs the first two) | our Steam support |
| `WineMono.swift` | Wine Mono's presence and download | our own |

## Our hooks in Madeira's files

Each is marked `Akvavit:` in the file. Everything else in Madeira's files is as
Madeira ships it.

| File | Hook |
|---|---|
| `app/Madeira/JITSetup.swift`, `JITNetwork.swift` | JIT uses our VPN (`AkvavitTunnel`). |
| `app/Madeira/JITPairing.swift` | The pairing name is the app's display name. |
| `app/Madeira/DockInstallers.swift` | `.cmd` installers, "newer version installed" counts as done, runtimes the app supplies, "Copy Folders". |
| `app/Madeira/SwiftSteam/Auth/` (`SteamCredentialAuth.swift`, `SteamQRAuth.swift`) | Sign-in polling survives the app going to the background. |
| `app/Madeira/WineProcessBridge.m` | 32-bit MFC into `syswow64`. |
| `build/ntdll-unix/virtual_ios.c` | Fixed-address file mappings in 32-bit programs (Anno 1602). |
| `build/win32u-unix/sysparams_ios.c` | Colour modes at 32, 16 and 8 bits (Railroad Tycoon II). |
