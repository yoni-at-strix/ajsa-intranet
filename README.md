# AJSA Intranet Services

Deployment repository for the Allied Joint Support Agency staff intranet, maintained by ICT Services.

## Services

| Path | Service | Stack | Segment |
|---|---|---|---|
| `/` | Intranet landing page | Apache httpd 2.4 (gateway) | DC1 + platform |
| `/clearance` | Clearance & Duty Travel Register (CDTR) | Java 8, Spring MVC, Tomcat 8.5, MySQL 5.7 | DC1 |
| `/access` | Site Access & Security Incident Desk (SASID) | PHP 7.2, Apache, MySQL 5.7 | DC1 |
| `/logistics` | Exercise Logistics Portal (ELP) | React, Node 18, PostgreSQL 14 | Platform |
| `/auth` | Single Sign-On | Keycloak 22, federated to the directory | Platform |
| (internal) | Staff directory | OpenLDAP | DC1 |

All three applications authenticate staff against the same directory. CDTR and SASID bind to the directory
themselves. ELP signs staff in through Single Sign-On, which is federated to the directory.

ELP checks the requester's clearance with CDTR over the personnel web service
(`/clearance/services/personnel`, SOAP 1.1) using the `svc-logistics` service account.

## Setup

Requires Docker with the Compose and Buildx plugins, and internet access for the first build.

```sh
git clone https://github.com/yoni-at-strix/ajsa-intranet.git
cd ajsa-intranet
sh setup.sh
```

`setup.sh` generates the site credentials into `.env`, builds every image, starts the services and waits
until Single Sign-On answers. The intranet is then at `http://localhost:8088`, reachable from this machine
only.

First start takes several minutes: the databases load their initial data and Single Sign-On builds its
configuration and imports the `ajsa` realm.

To serve other machines, give the URL staff will use:

```sh
sh setup.sh http://10.20.30.40
```

The gateway then listens on all interfaces, on the port in that URL (80 if none is given).

Running `setup.sh` again keeps the existing `.env`. To change the URL later, edit `.env` and run
`docker compose up -d`.

## Configuration

`.env` is written by `setup.sh` and is not committed. `.env.example` lists every setting.

- `BIND_ADDR` and `HTTP_PORT` set where the gateway listens.
- `PUBLIC_BASE_URL` must be the URL staff type in the browser. Single Sign-On tokens are issued for this URL.
  ELP rejects tokens from any issuer other than this one and those in `OIDC_ADDITIONAL_ISSUERS`.
- `SVC_LOGISTICS_PASSWORD` and `SVC_LOGISTICS_HASH` belong together. The directory image is built with the
  hash, so changing the password means changing both and running `sh reset.sh`.

## Start and stop

```sh
docker compose up -d
docker compose down
```

`down` keeps all data.

## Return to initial data

```sh
sh reset.sh
```

This deletes every data volume (directory, both databases, uploaded files) and starts again from the
initial data set.

## Layout

```
gateway/      reverse proxy and landing page
directory/    OpenLDAP image and initial staff, groups, service accounts
databases/    MySQL (cdtr, sasid) and PostgreSQL (elp, sso) images with initial data
sso/          Keycloak image and realm definition
apps/
  clearance/  CDTR
  access/     SASID
  logistics/  ELP (api, web)
```

## Notes for operators

- MySQL 5.7 and Tomcat 8.5.47 images are amd64 only.
- The gateway terminates plain HTTP. TLS is terminated upstream of this stack.
