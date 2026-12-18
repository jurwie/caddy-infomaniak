# caddy-infomaniak

[Caddy](https://caddyserver.com) with the [Infomaniak DNS plugin](https://github.com/caddy-dns/infomaniak), as a Docker image.

The plugin lets Caddy prove through DNS that a domain is yours. That gives you:

- certificates for servers that can't be reached from the internet, such as a home server
- wildcard certificates (`*.example.com`)

The image is the [official Caddy image](https://hub.docker.com/_/caddy) with one change: its `caddy` program includes the plugin.

> This is an image I maintain for my own server. You're welcome to use it, but there is no support. It isn't affiliated with Caddy or Infomaniak.

## Use

You need a domain with its DNS at Infomaniak, and an [API token](https://manager.infomaniak.com/v3/ng/accounts/token/list) with the scopes `domain:read`, `dns:read` and `dns:write` ([more about the token](https://github.com/libdns/infomaniak#create-your-api-token)).

`compose.yaml`:

```yaml
services:
  caddy:
    image: ghcr.io/jurwie/caddy-infomaniak:<version>
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
      - "443:443/udp" # HTTP/3
    environment:
      INFOMANIAK_API_TOKEN: ${INFOMANIAK_API_TOKEN:?set it in .env}
    volumes:
      - ./conf:/etc/caddy
      - ./data:/data # certificates and keys
      - ./config:/config
```

`conf/Caddyfile`:

```caddyfile
*.example.com {
	tls {
		dns infomaniak {env.INFOMANIAK_API_TOKEN}
	}

	@app host app.example.com
	handle @app {
		reverse_proxy app:8080
	}

	handle {
		abort
	}
}
```

Everything else works as in the official image: see [its documentation](https://hub.docker.com/_/caddy) and [Caddy's](https://caddyserver.com/docs/).

## Versions

Tags look like `2.11.9-r4`: the Caddy version, then the number of the build. All versions are on the [package page](https://github.com/jurwie/caddy-infomaniak/pkgs/container/caddy-infomaniak).

- There is no `latest` tag, so you always choose which version you run.
- The image is only built for `linux/amd64`.
- [Renovate](https://docs.renovatebot.com) proposes new versions of Caddy and the plugin. I merge them by hand.

## Check the signature

Every image is signed by the workflow in this repository with [Cosign](https://docs.sigstore.dev/cosign/), without a fixed key. To check that an image was really built here:

```sh
cosign verify ghcr.io/jurwie/caddy-infomaniak:<version> \
  --certificate-identity https://github.com/jurwie/caddy-infomaniak/.github/workflows/build.yaml@refs/heads/main \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
```

The certificate also shows which commit the image was built from.

Each image has a signed parts list (SBOM, in SPDX format) with everything that is in it:

```sh
cosign verify-attestation ghcr.io/jurwie/caddy-infomaniak:<version> --type spdxjson \
  --certificate-identity https://github.com/jurwie/caddy-infomaniak/.github/workflows/build.yaml@refs/heads/main \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com |
  jq -r '.payload' | base64 -d | jq '.predicate'
```

## Build it yourself

You need Docker. This builds the image as `caddy-infomaniak:test` and tests it:

```sh
./build
```

## Licence

The files in this repository are available under the [Apache License 2.0](LICENSE), the same as Caddy. The plugin has the MIT licence.
