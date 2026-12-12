<!--- Hugo front matter used to generate the website version of this page:
linkTitle: How to write conventions
aliases: [/docs/specs/semconv/general/how-to-define-semantic-conventions]
--->

# How to write semantic conventions

**Status**: [Development][DocumentStatus]

<!-- START doctoc -->

- [Defining new conventions](#defining-new-conventions)
  - [Best practices](#best-practices)
    - [Prototyping](#prototyping)
    - [Defining attributes](#defining-attributes)
    - [Defining enum attribute members](#defining-enum-attribute-members)
    - [Defining spans](#defining-spans)
      - [Span type](#span-type)
      - [What operation does this span represent](#what-operation-does-this-span-represent)
      - [Naming pattern](#naming-pattern)
      - [Status](#status)
      - [Kind](#kind)
      - [Attributes](#attributes)
    - [Defining metrics](#defining-metrics)
      - [What does this metric measure](#what-does-this-metric-measure)
      - [Instrument](#instrument)
      - [Unit](#unit)
      - [Metric name](#metric-name)
      - [Metric attributes](#metric-attributes)
    - [Defining entities](#defining-entities)
    - [Defining events](#defining-events)
  - [Model annotations](#model-annotations)
- [Modifying conventions](#modifying-conventions)
- [Stabilizing existing conventions](#stabilizing-existing-conventions)
  - [Migration plan](#migration-plan)

<!-- END doctoc -->

This document describes requirements, recommendations, and best practices on how to define conventions
for new areas or make substantial changes to the existing ones.

## Defining new conventions

- New conventions MUST have a group of codeowners. See [project management](https://github.com/open-telemetry/community/blob/main/project-management.md) for more details.
  <!-- TODO: add CI check for CODEOWNERS file (when a new area is added) -->
- New conventions SHOULD be defined in YAML files. See [YAML Model for Semantic Conventions](/model/README.md) for the details.
- New conventions SHOULD be defined with `development` stability level.
- New conventions SHOULD include telemetry signal definitions (spans, metrics, events, resources, profiles) and MAY include new attribute definitions.

### Best practices

> [!NOTE]
>
> This section contains non-normative guidance.

Please read [T-Shaped Signals](t-shaped-signals.md)
for guidance on how to approach creating Semantic Conventions through defining
key use cases for conventions.

#### Prototyping

It is strongly recommended to prototype proposed conventions in one or more instrumentations and:

- validate the feasibility of collecting the proposed telemetry and attributes, ensuring the information is available and can be gathered with reasonable overhead,

- confirm that the proposed terminology applies across the diverse libraries and technologies covered by the conventions,

- provide actionable guidance to instrumentation authors on when and how to collect attributes and record telemetry,

- evaluate how the new or updated telemetry integrates with other instrumentation layers, identifying gaps, duplication, or opportunities to improve the end user experience.

#### Defining attributes

Reuse existing attributes when possible. Look through [existing conventions](/docs/registry/attributes/) for similar areas,
check out [common attributes](/docs/general/attributes.md).
Semantic conventions authors are encouraged to use attributes from different namespaces.

Consider adding a new attribute if all of the following apply:

- It provides a clear benefit to end users by enhancing telemetry.
- There is a clear plan to use the attributes when defining spans, metrics, events, resources, or other telemetry signals in semantic conventions.
- There is a clear plan on how these attributes will be used by instrumentations

Semantic convention maintainers may reject the addition of a new attribute if its benefits
and use-cases are not yet clear.

When defining a new attribute:

- Follow the [naming guidance](/docs/general/naming.md)
- Provide descriptive `brief` and `note` sections to clearly explain what the attribute represents.
  - If the attribute represents a common concept documented externally, include relevant links.
    For example, always link to concepts defined in RFCs or other standards.
  - If the attribute's value might contain PII or other sensitive information, explicitly call this out in
    the `note`.

    Include a warning similar to the following: <!-- TODO: update existing semconv -->

    ```yaml
      - id: user.full_name
        ...
        note: |
          ...

          > [!WARNING]
          >
          > This attribute contains sensitive (PII) information.
    ```

- Use the appropriate [attribute type](https://github.com/open-telemetry/weaver/blob/main/schemas/semconv-syntax.md#type)
  - If the value has a reasonably short (open or closed) set of possible values, define it as an enum.
  - If the value is a timestamp, record it as a string in ISO 8601 format.
  - For arrays of primitives, use the array type. Avoid recording arrays as a single string.
  - Arrays should be homogeneous, meaning all elements share the same type and represent the same concept.
    For example:
    - Latitude and longitude should be defined as separate attributes (`geo.lat` and `geo.lon`)
      rather than combining them into a single array, as they represent distinct concepts.
  - Use the template type to define attributes with dynamic names (only the last segment of the name should be dynamic).
    This is useful for capturing user-defined key-value pairs, such as HTTP headers.
  - Represent complex values as a set of flat attributes whenever possible.
    - Complex or structured attributes (not listed in the
      [set of standard attributes](https://opentelemetry.io/docs/specs/otel/common/#attribute))
      could be referenced on events and spans (![Development](https://img.shields.io/badge/-development-blue)) only.

      Semantic convention authors should assume that backends do not index individual properties of complex attributes,
      that querying or aggregating on such properties is inefficient and complicated,
      and that reporting complex attributes carries higher performance overhead.

- Define new attributes with `development` stability.
- Provide realistic examples
- Attributes should generally have bounded values (for example, strings under 1 KB or small arrays).
  When captured data is unbounded by nature (such as queries, payloads, or raw records):
  - Mark the attribute in the registry with:

    ```yaml
    annotations:
      value:
        unbounded_size: true
    ```

    This annotation renders a warning advising applications to configure SDK attribute limits and instrumentations to enforce safety size limits.
  - Unbounded attributes MUST NOT be `required` on any signal or attribute group.
  - Consider defining a corresponding reference attribute (see [attributes referencing external content](/docs/general/naming.md#attributes-referencing-external-content)).

Consider the scope of the attribute and how it may evolve in the future:

- When defining an attribute for a narrow use case, think about potential broader use cases.
  For example, if creating a system-specific attribute, evaluate whether other systems
  in the same domain might need a similar attribute in the future.

  Similarly, instead of defining a simple boolean flag indicating a success or failure, consider a
  more extensible approach, such as using a `foo.status_code` attribute to include additional details.

- When defining a broad attribute applicable across multiple domains or systems,
  check for existing standards or widely accepted best practices in the industry.
  Avoid creating generic attributes that are not based on established standards.

> [!NOTE]
>
> When defining conventions for areas with multiple implementations or systems — such as databases,
> or cloud providers — it can take time to strike the right balance between being
> overly generic and not generic enough.
>
> Start with experimental conventions, document how they apply to a diverse range
> of providers, systems, or libraries, and prototype instrumentations.
>
> The end user experience should serve as the primary guiding principle:
>
> - If the attribute is expected to be used in general-purpose metrics for the area,
>   consider introducing a common attribute.
>
>   For example, most messaging systems have a concept like a queue or topic.
>   Queue or topic names are critical for latency and throughput metrics and
>   equally important for spans to debug and visualize message flow.
>   This indicates the need for a generic attribute representing any type of messaging destination.
>
> - If the attribute represents something useful in a narrow set of scenarios or
>   is specific to certain system metrics, spans, or events, it likely does not need to be generic.

#### Defining enum attribute members

Enum attributes generally fall into three main categories:

**Complete enums** document all possible values. For example, `cpu.mode` covers
all known CPU modes. Metrics like `system.cpu.time` depend on having all modes
defined. Authors should document all known values upfront, though new values
may be added later to support new operating systems or CPU architectures.

**Open enums** like `error.type`, `cloud.provider`, and `cloud.platform`
allow conventions and instrumentations to define their own applicable values
without adding them to semantic conventions first. Values used by only one
implementation can be documented with that implementation. When proposing a
well-known value here, look for another independent implementation that uses
the same value and link to both in the proposal. This helps reviewers assess
whether the value is useful beyond one implementation.

**System identifier enums** specify a system, project, provider, product, or protocol.
For example, `db.system.name` contains database names like `mongodb` or `mysql`.

System identifier enums help differentiate telemetry signals. MongoDB and MySQL
both follow general database conventions, but populate attributes like `db.collection.name` differently and have system-specific attributes. Each system has its own span
definitions and documentation.
See [MongoDB](/docs/db/mongodb.md) and [MySQL](/docs/db/mysql.md) as examples
and check out [system-specific naming](../general/naming.md#system-specific-attributes)
for naming guidance.

> [!IMPORTANT]
> System identifier enums don't need to list every possible system, component, or technology.
>
> OpenTelemetry instrumentations that use enum attributes SHOULD document their values before releasing **stable** artifacts and MAY support undocumented values in unstable artifacts or behind a feature flag.

Only define new system identifiers when you also document how conventions apply
to that system. For example, when adding a new `db.system.name` value, create
documentation and span definitions that show how generic attributes work for that
database.

#### Defining spans

Spans describe individual executions of specific operations within a trace.

When to define spans:

- The corresponding operation is significant for your observability needs.
- The operation has duration.

For example, define spans for operations that involve one or more network calls.

> [!NOTE]
>
> Known exception: [messaging `create`](/docs/messaging/messaging-spans.md#operation-types) span
> is defined for a local call. This is necessary when publishing batches of
> messages to ensure each message has a unique context and can be traced
> individually end-to-end.

When not to define spans:

- For point-in-time occurrences - use events instead.
- For short operations that don't involve out-of-process calls, such as serialization
  or deserialization.
- If there is an existing span definition that captures a very similar operation.
  For example, a DB client span represents DB query execution from ORM or DB
  driver perspectives. Both layers could be instrumented, but inner layers may be
  suppressed to reduce duplication.

> [!IMPORTANT]
>
> It's a common practice to accompany a span definition with:
>
> - A metric that measures the duration of the same operation.
> - An event that records exceptions that prevent this operation from completing
>   successfully.
>
> For example, the `http.client.request.duration` metric and
> `http.client.request.exception` event are recorded alongside the corresponding
> HTTP client span.

A span definition, identified by its type, should describe the
[operation it represents](#what-operation-does-this-span-represent),
the [naming pattern](#naming-pattern), considerations for setting span [status](#status),
the [span kind](#kind), and the list of applicable [attributes](#attributes).

##### Span type

Choose a span type following the [span type conventions](/docs/general/naming.md#span-types).

Use one type for spans that follow the same definition, even when their names
differ. Define the span name format following the [naming pattern guidance](#naming-pattern).

Define a new span type for a distinct operation. Use a span refinement when
specializing an existing operation for a system or library. Refinements inherit
the span type through their `ref`; their IDs do not define new span types.

See Weaver's [v2 syntax for spans and refinements](https://github.com/open-telemetry/weaver/blob/main/schemas/semconv-syntax.v2.md#spans-definition)
for YAML authoring details.

##### What operation does this span represent

Define the scope and boundaries of the operation:

- When the span starts and ends.
- If this span represents a client call, specify whether it captures the logical call
  (as observed by the API caller) or the physical call (per-attempt).
- Define a different span for different operations - e.g., when spans have different
  kinds or a significantly different set of attributes.
  For example, HTTP client and server spans are two independent definitions.
  Messaging publishing and receiving are also different span types.

##### Naming pattern

- Span names must have low cardinality and should provide a reasonable grouping
  for that operation. See [Span name guidelines](https://opentelemetry.io/docs/specs/otel/trace/api/#span)
  for details.

- Span names usually follow the `{action} {target}` pattern. For example, `send orders_queue`.

- Span names should only include information that's available as span attributes.
  That is, `{action}` and `{target}` are usually also available as attributes and
  are used on metrics describing that operation.

- Static text should not be included in span names but can be used as a fallback.
  For example, we use `GET /orders/{id}` instead of `HTTP GET /orders/{id}` for HTTP
  server span names.

- Provide fallback values in case some of the attributes used in the span name are not
  available or could be problematic in edge cases (e.g., have high cardinality).

- If a span name can become too long, define limits and truncation strategies
  (e.g., DB conventions define a 255-character limit).

##### Status

Define what constitutes an error for that operation.

If there are no special considerations, reference the [Recording errors](/docs/general/recording-errors.md)
document.

Certain conditions can't be clearly classified as errors or non-errors (such as cancellations,
HTTP 404, and others). Avoid using strict requirements — allow instrumentations
to leverage additional context to provide a more accurate status.

##### Kind

All span definitions MUST include a specific [span kind](https://opentelemetry.io/docs/specs/otel/trace/api/#spankind). One span definition can
only mention one span kind.

##### Attributes

Capture only the important details of the specific operation. Parent operations or sub-operations
will have their own spans.

For example, when recording a call to upload a file to an object store,
include the endpoint, operation name (such as upload file), collection, and object
identifier. Don't include details of the underlying HTTP/gRPC requests unless
there is a strong reason to do so.

Only include attributes that bring clear value — this keeps telemetry
volume and performance overhead low. Don't try to capture all available details.
When in doubt, don't reference additional attributes - they can be added incrementally
based on feedback.

Define which additional properties this span needs to be useful:

- Include the `error.type` attribute. If the operation you're describing typically has a
  domain-specific error code, include that as a separate attribute as well.
  Document which error codes constitute an error.

- Include `server.address` and `server.port` on client spans. They represent the logical server
  name and port; semantic conventions that refer to these attributes SHOULD specify what they mean
  in their context.

- Include applicable `network.*` attributes on spans that describe network calls.
  See [Choosing network address and port attributes](/docs/network/choosing-network-attributes.md)
  for help picking among `client.*` / `server.*`, `source.*` / `destination.*`, and
  `network.local.*` / `network.peer.*`.

- Include some form of operation name to describe the action being performed.

  For example, in the case of HTTP, it's `http.request.method`; in the case of RPC,
  it's `rpc.method`; for messaging, `messaging.operation.name`; and for GenAI, `gen_ai.operation.name`.
  This attribute typically serves as the `{action}` in the span name and may be used
  across multiple span definitions within the same domain.

- Identify other important characteristics such as the operation target (DB collection,
  messaging queue, GenAI model, object store collection), input parameters, and
  result properties that should be recorded on the span.

- When referencing an attribute:
  - Specify if an attribute is relevant for head-sampling. Such attributes should be
    provided at start time so that they will be passed to the sampler. Usually, these are
    attributes that have low cardinality and are easy to obtain.
  - Specify [requirement level](/docs/general/attribute-requirement-level.md).
    Only absolutely essential (and always available) attributes can be `required`.
    Attributes that may include sensitive information, are expensive to obtain,
    or are verbose, should be `opt-in`.
  - Update the brief and note to tailor the attribute definition to that operation.

#### Defining metrics

Metrics describe aggregated behavior: how many operations happened, how long they
took, how much of a resource is used. Define metrics for the questions users need to
answer on dashboards and alerts without inspecting individual operations.

Good candidates for metrics include:

- The duration of an operation that is also described by a span.
  For example, `http.client.request.duration` accompanies the HTTP client span.
- The current amount, limit, or utilization of a resource, such as memory, connections
  in a pool, or messages in a queue.
- Counts of discrete occurrences that are relevant in aggregate, such as page faults or
  dropped packets.

When not to define metrics:

- If the value can be derived from another metric. For example, the number of
  requests can be derived from the count of a `*.duration` histogram, so a separate
  request counter is not necessary. A derived metric can still be defined as a
  convenience, but it should be `opt-in`, like `system.cpu.utilization`, which is
  derived from `system.cpu.time`.
- If the metric is only meaningful with high-cardinality attributes, such as
  a user, request, or object identifier. Consider spans or events instead.
- If there is an existing metric that measures a very similar thing. Reuse it,
  possibly with additional attributes.

A metric definition covers [what it measures](#what-does-this-metric-measure), the
[instrument](#instrument), [unit](#unit), [name](#metric-name),
[attributes](#metric-attributes), and
[requirement level](/docs/general/signal-requirement-level.md). Make metrics that are
expensive, sensitive, or not essential for most applications `opt-in`.

See also the [general metrics guidelines](/docs/general/metrics.md).

##### What does this metric measure

- Describe when and how the value is recorded. For example, state when the duration
  measurement starts and ends, which event increments a counter, how failed or
  cancelled operations are counted, or whether the value is reported by the
  instrumented system or computed by the instrumentation.
- If the metric accompanies a span, measure the same operation the span represents,
  so that span and metric data can be correlated.
- If the metric represents a client call, specify whether it captures the logical call
  or individual attempts.
- Define separate metrics for distinct operations or measurements, the same way
  you'd define separate spans. Don't combine operations that aren't meaningful to
  aggregate together, or different kinds of measurements, into one metric.
  Attributes that apply only to some operations can be conditionally required.

##### Instrument

Pick the instrument based on how the value behaves and how it will be aggregated:

- **Histogram** - for distributions of individual measurements, such as operation
  durations or payload sizes. Consider recommending
  [`ExplicitBucketBoundaries`](https://opentelemetry.io/docs/specs/otel/metrics/api/#instrument-advisory-parameters)
  suitable for the expected value range, see
  [Duration histogram bucket boundaries](/docs/general/metrics.md#duration-histogram-bucket-boundaries).
- **Counter** - for monotonically increasing values, such as the number of bytes
  sent or the total CPU time.
- **UpDownCounter** - for additive values that can increase and decrease, such as the
  number of active requests, the number of items in a queue, or the memory in use,
  where summing values across instances is meaningful.
- **Gauge** - for non-additive values sampled at a point in time, such as a temperature
  or a utilization ratio, where summing values across instances is not meaningful.
  Prefer UpDownCounter whenever the value is additive, see
  [Asynchronous Gauge](https://opentelemetry.io/docs/specs/otel/metrics/api/#asynchronous-gauge).

To represent which state from a closed set something is in, follow the
[status metrics](status-metrics.md) pattern.

See [Instrument types](/docs/general/metrics.md#instrument-types) and
[Consistent UpDownCounter timeseries](/docs/general/metrics.md#consistent-updowncounter-timeseries)
for additional requirements.

##### Unit

Follow the [instrument units](/docs/general/metrics.md#instrument-units) guidance.

##### Metric name

Follow the [naming guidelines](/docs/general/naming.md), in particular the
[metric naming rules](/docs/general/naming.md#metrics) and the
[well-known instrument names](/docs/general/naming.md#instrument-naming).

Name the metric after the domain it describes, usually the namespace of its
domain-specific attributes. For example, `http.server.request.duration` uses `http.*`
even though it also has `server.port` and `error.type`. Put attributes that apply to a
single metric under that metric's namespace, see
[signal-specific attributes](/docs/general/naming.md#signal-specific-attributes).

##### Metric attributes

Each attribute can multiply the number of timeseries a metric produces by up to the
number of distinct values it can take. Only include attributes that are useful for grouping
or filtering in aggregate.
A query that doesn't filter or group by any attribute should still return meaningful
data. For example, a token usage histogram with an input/output attribute, or a
metric whose attribute separates usage from limit, should be split into separate
metrics. Attribute values should partition the total: don't report a total series
alongside series for its subsets (for example, `state=all` next to `state=used` and
`state=free`), or summing across the attribute double-counts.
See the [general metrics guidelines](/docs/general/metrics.md#general-guidelines).

- Attributes should have low cardinality. Record high-cardinality identifiers and
  unbounded values, such as user, session or request IDs, full URLs, raw paths, or
  free-form messages, on spans or events instead.
- Reuse [registry](/docs/registry/attributes/README.md) attributes with the same
  meaning they have on spans and other signals.
- Specify a [requirement level](/docs/general/attribute-requirement-level.md) for each
  attribute. Attributes that may have high cardinality, including attacker-controlled
  values such as request headers, [must be `opt-in`](/docs/general/attribute-requirement-level.md#requirement-levels).
  Expensive or sensitive attributes should be `opt-in` too. Explain the risk in the
  attribute's `note`, as [HTTP metrics](/docs/http/http-metrics.md) do for `server.address`.
- For metrics that describe operations that can fail, follow
  [Recording errors on metrics](/docs/general/recording-errors.md#recording-errors-on-metrics).

Relation to span attributes:

When a metric and a span describe the same operation, metric attributes should be a
subset of span attributes, so users can find spans matching a metric's dimensions.
Not every span attribute belongs on the metric: leave out ones that are
high-cardinality, expensive, or sensitive. If a metric attribute describes the
operation, add it to the span too, unless there's a deliberate reason not to.

#### Defining entities

Follow the [Entity Modeling Guide](resource-and-entities.md).

#### Defining events

Follow the [Semantic conventions for events](/docs/general/events.md).

### Model annotations

Definitions in `model/` can carry `annotations` read by Weaver, markdown templates, policies, or downstream code generators.
Pull requests that introduce a new annotation SHOULD add it to the table below.

| Annotation | Meaning | Read by | Reference |
| --- | --- | --- | --- |
| `code_generation.metric_value_type` | Numeric value type (`int` or `double`) for a metric instrument. | Language codegen templates | - |
| `code_generation.exclude` | Excludes a definition from generated code and naming checks. | Weaver JQ helpers, weaver-packages naming policies | [Weaver Forge JQ filters](https://github.com/open-telemetry/weaver/blob/main/crates/weaver_forge/README.md#jq-filters-reference), [naming policy](https://github.com/open-telemetry/opentelemetry-weaver-packages/blob/main/policies/check/naming_conventions/README.md) |
| `dependency_resolution.exclude` | Excludes a definition from dependency resolution. | Weaver resolver | [Weaver v2 syntax](https://github.com/open-telemetry/weaver/blob/main/schemas/semconv-syntax.v2.md#dependency-resolution-annotations) |
| `markdown.omit_enum_table` | Omits the generated enum values table in markdown docs. | Markdown templates | [Markdown templates](https://github.com/open-telemetry/opentelemetry-weaver-packages/blob/main/templates/docs/markdown/README.md#hiding-pinned-enum-tables) |
| `value.unbounded_size` | Marks an attribute with unbounded values; renders a size-limit warning and forbids `required` on signals or attribute groups. | Markdown templates, weaver-packages policies | [Defining attributes](#defining-attributes), [Markdown templates](https://github.com/open-telemetry/opentelemetry-weaver-packages/blob/main/templates/docs/markdown/README.md#unbounded-attribute-values) |
| `enum_fallback` | Names the fallback member ID of an enum (for example, `other` on `error.type`); omits the enum values table when the fallback is the only active member. | Markdown templates (`/templates/registry/markdown/enum_macros.j2`) | - |

Weaver packages policies also support policy exception annotations when an intentional exception is needed:
`naming_conventions.policy_exceptions` ([naming policy](https://github.com/open-telemetry/opentelemetry-weaver-packages/blob/main/policies/check/naming_conventions/README.md)),
`stability.policy_exceptions` ([stability policy](https://github.com/open-telemetry/opentelemetry-weaver-packages/blob/main/policies/check/stability/README.md)),
and `compatibility.policy_exceptions` ([backwards-compatibility policy](https://github.com/open-telemetry/opentelemetry-weaver-packages/blob/main/policies/check/backwards-compatibility/README.md)).

## Modifying conventions

Check the proposed change against the [stability guarantees][stability].
Reuse existing attributes when their meaning matches, and
[prototype](#prototyping) non-trivial changes in the relevant instrumentations.

If a change requires users to migrate, include a [migration plan](#migration-plan).
See [Discuss the change](/CONTRIBUTING.md#discuss-the-change) for the issue and
pull request workflow. [Check new convention](/CONTRIBUTING.md#3-check-new-convention)
explains how to use the `deprecated` field and run `make check-policies`.

## Stabilizing existing conventions

- All conventions MUST be defined in YAML before they can be declared stable
- Conventions that are not used by instrumentations MUST NOT be declared stable

### Migration plan

When changing a convention that instrumentations or consumers already use,
explain how they can move to the new convention. Name each deprecated
definition and its replacement and show what changes in the emitted telemetry.
Describe the migration in the issue and in the
[changelog entry](/CONTRIBUTING.md#5-changelog) so users can find it when the
change is released.

[DocumentStatus]: https://opentelemetry.io/docs/specs/otel/document-status/
[stability]: https://opentelemetry.io/docs/specs/otel/versioning-and-stability/#semantic-conventions-stability
