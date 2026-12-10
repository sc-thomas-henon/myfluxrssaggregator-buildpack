# MyFlux RSS Aggregator buildpack

A custom Scalingo buildpack for the MyFlux RSS Aggregator Go application. It compiles the `cmd/myfluxrssaggregator` binary, configures persistent Go build caches and provides default Scalingo process types.

## Usage

Add this buildpack to a MyFlux application on Scalingo, before deploying the repository. The application must contain `go.mod` and `cmd/myfluxrssaggregator/main.go` at its root.

The buildpack compiles the application with the Go toolchain available in the selected Scalingo stack. `GOVERSION` can be used to configure that toolchain in the builder environment. Set `CGO_ENABLED=1` only if a deployment requires cgo and its native toolchain is installed.

The buildpack creates these default processes when the application has no `Procfile`:

```procfile
postdeploy: myfluxrssaggregator migrate
web: myfluxrssaggregator serve
worker: myfluxrssaggregator worker
```

MyFlux needs a PostgreSQL add-on and `DATABASE_URL`. Configure `BASE_URL` and a production `SESSION_SECRET` (at least 32 characters). The application manifest also defines the OAuth/MCP defaults and the generated session secret.

## Buildpack interface

- `bin/detect`: accepts only the MyFlux application layout.
- `bin/compile`: loads Scalingo's environment files, downloads modules, builds the binary, and installs the runtime profile script.
- `bin/release`: declares web and worker process defaults.

## Local checks

```sh
./test/smoke.sh
shellcheck bin/* test/smoke.sh
```
