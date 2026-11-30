# Phase02 — native WebView cleanup proposal

Date:2026-11-30
Status: owner approved PE-008; bounded Add Account adapter implemented/tested; device verification pending
Authority: architecture10.4; D-184/D-185, D-232/D-237; AGENTS platform rule7.

## Concrete operation

After ending all live game Stages, await WebView cookie removal, persistent JavaScript storage removal and resource-cache removal, before adopting another account's credentials. Any plugin exception prevents adoption and is surfaced through the existing retryable flow. Do not swallow unsupported-operation errors as cleanup success. IoJsonTransport credentials and pending financial records are outside this native WebView operation.

Common APIs: CookieManager.instance().deleteAllCookies() and InAppWebViewController.clearAllCache(includeDiskFiles:true). A false cookie-removal result can mean no cookies were present; it is not itself a failed transport call. The platform-specific storage operation is:

- Android: await WebStorageManager.instance().deleteAllData(). The installed1.1.3 Android implementation dispatches Android WebStorage.deleteAllData; it covers JavaScript Web Storage. Destroying live Stages first removes their session storage context.
- iOS: await WebStorageManager.instance().removeDataModifiedSince(dataTypes:WebsiteDataType.ALL,date:DateTime.fromMillisecondsSinceEpoch(0,isUtc:true)). The installed1.1.2 iOS implementation dispatches WKWebsiteDataStore removal; ALL includes local/session storage, cookies, IndexedDB and caches. Its deleteAllData is unimplemented, so blindly calling the Android method on both targets fails before native dispatch.

The OS selection is exclusively in app/platform under registered, owner-approved PE-008. No different product appearance, timing, navigation, permissions, authentication authority or pending-operation policy is introduced. Unsupported non-product hosts throw a clear StateError, never return successful cleanup. Unit tests replace the native boundary explicitly.

## Evidence and required verification

Locked dependency source: flutter_inappwebview6.1.5; flutter_inappwebview_android1.1.3; flutter_inappwebview_ios1.1.2; platform_interface1.3.0+1 under the local public package cache. Relevant paths are lib/src/web_storage/web_storage_manager.dart in both native packages, platform_interface lib/src/web_storage/platform_web_storage_manager.dart, and iOS Classes/InAppWebView/InAppWebViewManager.swift for resource-cache scope. clearAllCache alone removes resource caches, not all private storage.

test/app/platform/web_storage_capability_test.dart invokes both actual locked Dart plugin implementations against an explicit MethodChannel seam, checks valid dispatch and demonstrates the unsupported reverse methods. This is dependency-contract evidence, not native-device deletion proof. After approval, test cleanup ordering, awaited completion, failures preventing adoption, retry, unchanged JSON-session credentials and separate pending records. Final gate still requires device storage/cookie isolation across two accounts; Windows mocks cannot prove it.

Terminal probe evidence: evidence/phase-02/web-storage-capability-verified.log11 PASS/exit0 (two plugin probes plus nine Add Account regressions); the later switcher-controller-capability-verified.log14 PASS/exit0 includes the same two probes. The initial probe had ambiguous imports between the public plugin's deprecated wrappers and the actual native implementations; explicit native-package prefixes corrected the test. The failed attempt remains in web-storage-capability-probe.log. The test imports the actual locked transitive implementations deliberately and has narrowly documented dependency-lint annotations; runtime dependency declarations were not changed. PE-008 approval was requested from the owner; no platform entry or product OS branch has been added while the answer is pending.

This proposal neither changes Figma nor accepts any visual residual. Phase02 stays IN_PROGRESS and Phase03 remains unstarted.

The owner approved the exact adapter and ordering on2026-11-30. PE-008 is registered; no further confirmation is needed for this implementation. Earlier pending statements above describe the pre-approval state.

Implemented evidence: evidence/phase-02/webview-cleanup-runtime-verified.log25 PASS/exit0, including nine adapter cases and the actual Add Account binding ordering/failure/logout cases. Native device verification and full ordered-session orchestration remain open.
