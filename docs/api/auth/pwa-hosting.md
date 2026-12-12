# PWA hosting (P8, D-470)

The Flutter web build is a same-origin PWA. The browser owns the HttpOnly session cookies (`AuthToken`, `AuthRemember`,
`PlayerPreAuth`); Dart never reads, stores or sends a token (`BrowserJsonTransport`).

## Required topology

- Serve `build/web` from the **player host** (for example `https://player.example.com`).
- Proxy `/api/` on that same host to the gateway. The gateway allows only same-origin (`Cors:AllowedOrigins=[]`) and an
  `Origin` equal to the called host; a separate app host will fail every pre-auth call.
- The app derives its API as `<page origin>/api/persons` and sends no `Origin` of its own (the browser sets it). No
  `--dart-define` is needed for the web build beyond `APP_ENV` (`stage` or `prod`).
- A release build requires https. Plain http only works with a debug run (`flutter run -d web-server`).

```powershell
flutter build web --release --dart-define=APP_ENV=prod
```

## Headers (edge or nginx)

| Header | Value |
|---|---|
| `Strict-Transport-Security` | `max-age=31536000; includeSubDomains` |
| `Content-Security-Policy` | `default-src 'self'; connect-src 'self'; img-src 'self' data: blob: https:; style-src 'self' 'unsafe-inline'; script-src 'self' 'wasm-unsafe-eval'; frame-ancestors 'none'; base-uri 'self'; object-src 'none'` (adjust `img-src` to the real media host; CanvasKit is bundled, not loaded from a CDN) |
| `X-Content-Type-Options` | `nosniff` |
| `Referrer-Policy` | `strict-origin-when-cross-origin` |
| `Cache-Control` | `no-store` for `/api/` and `index.html`; long-lived for hashed assets only |

## Service worker

Flutter's service worker caches static assets only. It must never cache `/api/` or an HTML shell served with a session.
Keep the proxy answering `/api/` with `Cache-Control: no-store`.

## What is not on the web

No secure storage and no multi-account switching (the cookie is the browser's). SMS autofill, push permission, the
native game installer and the camera adapters are native-only; they stay capability-off on web. Local development
account tools (`APP_ENV=dev`) need the native transport.
