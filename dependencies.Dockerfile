# DO NOT BUILD
# This file is just for tracking dependencies of the semantic convention build.
# Dependabot can keep this file up to date with latest containers.

# Weaver is used to generate markdown docs, and enforce policies on the model.
FROM otel/weaver:v0.30.0@sha256:1a9837faa7794f8a69f2bfe1f79be5cf5bd0055a07d4b38b8b4ec4cb961070e2 AS weaver

# OPA is used to test policies enforced by weaver.
FROM openpolicyagent/opa:1.23.2@sha256:f57f4160734681b7214bc24d9f39492de30aef329159fda6fed053b5b0ad8363 AS opa

# Lychee is used for checking links in documentation.
FROM lycheeverse/lychee:sha-0a96dc2@sha256:2d397eb32e4add073deb5af328f7d644538cd62c007892c57b57551b073b6a12 AS lychee
