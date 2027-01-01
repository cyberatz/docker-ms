# docker-ms

A minimal static site served by Nginx, with a GitHub Actions workflow that
builds the image from the root `Dockerfile` and publishes it to GitHub Container
Registry (GHCR).

## Run locally

```sh
docker build -t docker-ms .
docker run --rm -p 8080:80 docker-ms
```

Open <http://localhost:8080>.

## Publish

The workflow builds on pull requests targeting `main` and publishes on pushes
to `main` or tags beginning with `v`. Published images are available at
`ghcr.io/cyberatz/docker-ms`; pushes to the default branch also receive the
`latest` tag. The workflow uses the repository's `GITHUB_TOKEN` to authenticate
to GHCR, so no additional secret is required.
