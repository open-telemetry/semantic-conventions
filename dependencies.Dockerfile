# DO NOT BUILD
# This file is just for tracking dependencies of the semantic convention build.
# Dependabot can keep this file up to date with latest containers.

# Weaver is used to generate markdown docs, and enforce policies on the model.
FROM ghcr.io/apeirora/weaver:gh-diagnostics-fix@sha256:a13016dc3d86385aada68fac232442e5b90c6bb7359a35d843391676517cfe3b AS weaver

# OPA is used to test policies enforced by weaver.
FROM openpolicyagent/opa:1.23.0@sha256:e9feba5a5a7c563f8f2f99a14561f0eb828a49b952ef1f4be1a7a8260c7341c0 AS opa

# Lychee is used for checking links in documentation.
FROM lycheeverse/lychee:sha-0a96dc2@sha256:2d397eb32e4add073deb5af328f7d644538cd62c007892c57b57551b073b6a12 AS lychee
