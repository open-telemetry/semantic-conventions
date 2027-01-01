<!--- Hugo front matter used to generate the website version of this page:
cascade:
  body_class: otel-docs-spec
  github_repo: &repo https://github.com/open-telemetry/semantic-conventions
  github_subdir: docs
  path_base_for_github_subdir: tmp/semconv/docs/
  github_project_repo: *repo
redirects:
  - { from: 'attributes-registry/hardware', to: 'registry/hw' }
  - { from: 'attributes-registry/oracledb', to: 'registry/oracle' }
  - { from: 'attributes-registry/*', to: 'registry/:splat' }
  - { from: 'database/*', to: 'db/:splat' }
  - { from: 'general/logs', to: 'registry/log' }
  - { from: 'general/logs-general', to: 'registry/log' }
  # Registry pages moved from `registry/attributes/<page>` and `registry/entities/<namespace>`
  # to `registry/<namespace>/` and `registry/<namespace>/entities`.
  - { from: 'registry/attributes', to: 'registry' }
  - { from: 'registry/attributes/hardware', to: 'registry/hw' }
  - { from: 'registry/attributes/oracledb', to: 'registry/oracle' }
  - { from: 'registry/attributes/*', to: 'registry/:splat' }
  - { from: 'registry/entities/*', to: 'registry/:splat/entities' }
cSpell:ignore: semconv
auto_gen: below
linkTitle: Semantic conventions
--->

# OpenTelemetry semantic conventions

The Semantic Conventions define a common set of (semantic) attributes which provide meaning to data when collecting, producing and consuming it.
The Semantic Conventions specify among other things span names and kind, metric instruments and units as well as attribute names, types, meaning and valid values. For a detailed definition of the Semantic Conventions' scope see [Semantic Conventions Stability](https://opentelemetry.io/docs/specs/otel/versioning-and-stability/#semantic-conventions-stability).
The benefit to using Semantic Conventions is in following a common naming scheme that can be standardized across a codebase, libraries, and platforms. This allows easier correlation and consumption of data.

Semantic Conventions are defined for the following areas:

* **[General](general/README.md): General Semantic Conventions**.
* [CI/CD](cicd/README.md): Semantic Conventions for CI/CD systems.
* [Cloud Providers](cloud-providers/README.md): Semantic Conventions for cloud providers libraries.
* [CloudEvents](cloudevents/README.md): Semantic Conventions for the CloudEvents specification.
* [Database](db/README.md): Semantic Conventions for database operations.
* [Exceptions](exceptions/README.md): Semantic Conventions for exceptions.
* [FaaS](faas/README.md): Semantic Conventions for Function as a Service (FaaS) operations.
* [Feature Flags](feature-flags/README.md): Semantic Conventions for feature flag evaluations.
* [Generative AI](gen-ai/README.md): Moved to the [OpenTelemetry GenAI semantic conventions repository](https://github.com/open-telemetry/semantic-conventions-genai).
* [GraphQL](graphql/README.md): Semantic Conventions for GraphQL implementations.
* [HTTP](http/README.md): Semantic Conventions for HTTP client and server operations.
* [Messaging](messaging/README.md): Semantic Conventions for messaging operations and systems.
* [Network](network/README.md): Semantic Conventions for network communication.
* [Object Stores](object-stores/README.md): Semantic Conventions for object stores operations.
* [RPC](rpc/README.md): Semantic Conventions for RPC client and server operations.
* [System](system/README.md): System Semantic Conventions.
* [Test](test/README.md): Semantic Conventions for software tests.

Semantic Conventions by signals:

* [Events](general/events.md): Semantic Conventions for event data.
* [Logs](registry/log/README.md): Semantic Conventions for logs data.
* [Metrics](general/metrics.md): Semantic Conventions for metrics.
* [Profiles](general/profiles.md): Semantic Conventions for profiles.
* [Resource](resource/README.md): Semantic Conventions for resources.
* [Trace](general/trace.md): Semantic Conventions for traces and spans.

Configuration:

* [Configuration](configuration/README.md): Semantic convention related configuration options.

Also see:

* [How to write semantic conventions](how-to-write-conventions/README.md)
* [Non-normative supplementary information](non-normative/README.md)
