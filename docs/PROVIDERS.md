# Provider integration notes

Official documentation reviewed on 2026-09-07. These are future integration choices, not implemented streaming capabilities. All independent local-music functionality works without provider credentials.

## Spotify

Use a dedicated native adapter for App Remote, which controls playback in the installed Spotify app. It is not an audio URL source for the local `just_audio` player. Register a Spotify developer application, configure the Android package/signing fingerprint and redirect URI, then implement authorization and App Remote lifecycle handling. Spotify's Android SDK remains labeled beta. [Android SDK overview](https://developer.spotify.com/documentation/android), [Android setup and authorization](https://developer.spotify.com/documentation/android/tutorials/getting-started).

For Web API access from a public mobile client, use Authorization Code with PKCE, state verification, secure token storage and token refresh. Do not embed a client secret. Scope requests to implemented functionality. [PKCE guide](https://developer.spotify.com/documentation/web-api/tutorials/code-pkce-flow).

Current development mode requires the app owner to have Premium and allows up to five authenticated, allowlisted users. Wider distribution requires eligibility/review; do not assume a personal developer account can obtain extended quota. Recheck these rules before implementation. [Quota modes](https://developer.spotify.com/documentation/web-api/concepts/quota-modes).

The Web API playback-start endpoint requires Premium. Verify capabilities and account requirements separately for the chosen native SDK and each operation, and handle unsupported actions honestly. [Playback endpoint](https://developer.spotify.com/documentation/web-api/reference/start-a-users-playback).

## Apple Music

Use MusicKit's native SDKs: MusicKit for Swift on Apple platforms and MusicKit for Android for Android authorization/playback. Enable the relevant developer app capability and user consent. Check the user's music subscription and playback capabilities. Android requires manual Music User Token handling. [MusicKit overview](https://developer.apple.com/musickit/), [MusicKit framework](https://developer.apple.com/documentation/musickit), [user authentication](https://developer.apple.com/documentation/applemusicapi/user-authentication-for-musickit).

For signed developer tokens, configure a media identifier and private signing key through Apple's developer portal. Keep that private key on a server; deliver scoped/expiring tokens to clients. Provision the appropriate Apple developer membership, signing entitlements and an eligible subscriber account for testing. On iOS, add the Music usage description and MusicKit capability when implementing authorization; the local file picker does not access the protected Apple Music library.

## Boundaries

`TrackSource` and `sourceId` persist provider references. `MusicProvider` exposes availability and local URI resolution. The unconfigured implementations explicitly fail URI resolution. Future streaming adapters must own their provider-specific transport controls; they must not turn catalog IDs into downloadable local files. Add an explicit active-provider coordinator when introducing another transport.

Keep Playlist collections separate from provider playlists. Playlist synchronization, mixed-provider queues, provider audio downloading, cross-provider gapless playback, credentials and backend token services are not implemented or promised.
