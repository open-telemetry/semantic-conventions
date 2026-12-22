<!--- Hugo front matter used to generate the website version of this page:
linkTitle: Events
--->

# Semantic conventions for CI/CD span lifecycle events

**Status**: [Development][DocumentStatus]

A span is exported only when it ends, by the process that started it. Until then
a pipeline run that takes hours is invisible, and if that process restarts, the
span is lost. The lifecycle events in this document report such spans while they
run, and let a consumer rebuild them.

The **producer** is the instrumentation that emits the lifecycle events, for
example in a CI/CD controller. A **consumer**, for example a Collector component
or a backend, uses them in one of two ways: to show the live status of running
pipeline runs and task runs, or to rebuild the spans from the events. A
**takeover** happens when a process that didn't start a span, for example a
restarted CI/CD controller, emits the span's remaining lifecycle events.

These events are a prototype for
[span lifecycle events](https://github.com/open-telemetry/semantic-conventions/issues/2133);
see [Open questions](#open-questions).

<!-- START doctoc -->

- [Overview](#overview)
  - [Why `ended` when the span is exported](#why-ended-when-the-span-is-exported)
- [Emitting the events](#emitting-the-events)
- [Rebuilding spans](#rebuilding-spans)
  - [Merge rules](#merge-rules)
  - [Late and missing events](#late-and-missing-events)
  - [What a rebuilt span lacks](#what-a-rebuilt-span-lacks)
  - [Export and duplicates](#export-and-duplicates)
- [Pipeline run events](#pipeline-run-events)
  - [Pipeline run started](#pipeline-run-started)
  - [Pipeline run progress](#pipeline-run-progress)
  - [Pipeline run ended](#pipeline-run-ended)
- [Pipeline task run events](#pipeline-task-run-events)
  - [Pipeline task run started](#pipeline-task-run-started)
  - [Pipeline task run progress](#pipeline-task-run-progress)
  - [Pipeline task run ended](#pipeline-task-run-ended)
- [Open questions](#open-questions)

<!-- END doctoc -->

## Overview

The [pipeline run and pipeline task run spans](cicd-spans.md) may run for a long time.
Instrumentation MAY emit the following lifecycle events for them. Their severity
is DEBUG, so that users can keep or drop them with a minimum severity. If no
minimum severity is configured, they are exported.

| Span | Started | Progress | Ended |
| --- | --- | --- | --- |
| Pipeline run (`cicd.server.pipeline.run`) | `cicd.server.pipeline.run.started` | `cicd.server.pipeline.run.progress` | `cicd.server.pipeline.run.ended` |
| Pipeline task run (`cicd.pipeline.task`) | `cicd.pipeline.task.started` | `cicd.pipeline.task.progress` | `cicd.pipeline.task.ended` |

- `started` is emitted when the span starts. It carries the span's name, parent,
  TraceState and the attributes the event's definition lists, and MAY carry the
  span's other attributes.
- `progress` is emitted while the span runs, periodically (a heartbeat) and/or
  when the span changes. It SHOULD carry only what changed since the previous
  lifecycle event for the same span, and MAY repeat unchanged values, for
  example after a takeover.
- `ended` is emitted when the span ends. It carries the span's final name,
  status and the attributes its producer knows, so that a consumer can build the
  span from it alone, within the limits described in
  [What a rebuilt span lacks](#what-a-rebuilt-span-lacks).

The events are [log records with an event name](/docs/general/events.md). A log
record carries only the trace ID, span ID and trace flags of a span, so the
other span fields travel as attributes: `cicd.span.name`, `cicd.span.parent.id`,
`cicd.span.trace_state`, `cicd.span.start_time` and `otel.span.parent.origin`.

Example: a pipeline run where the controller restarts while the run is executing.

```text
t0  cicd.server.pipeline.run.started   trace=T span=S cicd.span.name="RUN build" cicd.span.parent.id=P
t1  cicd.server.pipeline.run.progress  trace=T span=S                                   (heartbeat)
t2  cicd.server.pipeline.run.progress  trace=T span=S cicd.pipeline.run.state=executing
    ... the controller restarts ...
t9  cicd.server.pipeline.run.ended     trace=T span=S cicd.span.name="RUN build" cicd.span.parent.id=P
                                       cicd.span.start_time=t0 cicd.pipeline.result=timeout
                                       otel.status_code=ERROR error.type=timeout
```

The example assumes that the instrumentation sets the span status to `Error` for
a timeout; which results do is still open, see
[#4429](https://github.com/open-telemetry/semantic-conventions/issues/4429).

A consumer that received all events can show the pipeline run as executing from
`t2` on, and builds a span from `t0` to `t9` with the attributes of the `ended`
event. A consumer that received only the `ended` event builds the same span,
because here `ended` carries everything the earlier events said about the span.

Use the events in one of two ways. For live status, keep the normally exported
span and show the lifecycle events next to it. To rebuild spans, drop the
exported span (see [Export and duplicates](#export-and-duplicates)) and accept
[what a rebuilt span lacks](#what-a-rebuilt-span-lacks).

### Why `ended` when the span is exported

The exported span also marks the end of the span and carries largely the same
data. A consumer that receives both the lifecycle events and the exported span
can match them by trace ID and span ID, so it doesn't strictly need `ended`.
`ended` is useful in these cases:

- A consumer receives only the events, for example because tracing isn't
  configured to export spans, or because the exported spans are dropped. Without
  `ended`, it can't tell a finished span from an abandoned one. The trace SDK is
  still needed, because it assigns the span's IDs.
- A deployment wants to route a single signal. To match events with exported
  spans, a consumer has to receive both signals, and with several consumer
  instances both have to reach the same instance.
- Another process ends the span, for example after a controller restart. The
  trace API can't resume a span or set its span ID, so exporting the original
  span from the new process needs SDK-specific code. Emitting `ended` needs only
  the public APIs: the trace API to restore the span context, and the Logs API.

## Emitting the events

Instrumentation that emits lifecycle events for a span type MUST support all
three, and emit each one when its definition calls for it. For example, a span
that ends within the heartbeat interval without changing has no `progress`
event. Instrumentation SHOULD set their severity to DEBUG (severity number 5),
also for the `ended` event of a failed span, so that a minimum severity keeps or
drops all lifecycle events of a span together.

The lifecycle events supplement the span, they don't replace it:

- Instrumentation creates the span as usual. The sampler decides about the span,
  the SDK assigns its IDs, and its children use it as their parent.
- The lifecycle events are emitted in addition. Each event's trace context
  (TraceId, SpanId and TraceFlags) MUST be the span's own; a consumer uses it to
  find the span.
- Every lifecycle event MUST set its Timestamp. Consumers order events by it
  (see [Merge rules](#merge-rules)), and an event without one can't be merged
  idempotently after a retry.
- The producer SHOULD emit the lifecycle events with the span's instrumentation
  scope. A rebuilt span takes its scope from the events, and deployments select
  the exported spans to drop by that scope (see
  [Export and duplicates](#export-and-duplicates)).
- The lifecycle events SHOULD only be emitted for sampled spans, so that the
  events and the span are sampled consistently.
- A producer that creates the span SHOULD set the span's start and end
  timestamps explicitly and use the same values as the timestamps of `started`
  and `ended`, because the trace API can't read them back.
- A producer SHOULD emit `progress` when the span changes, and a `progress`
  event without attributes (a heartbeat) when it emitted no lifecycle event for
  the span during the heartbeat interval, so that consumers know the span is
  still alive. A `progress` event's timestamp SHOULD be later than that of the
  previous lifecycle event for the same span, and SHOULD NOT be later than the
  span's end time.
- A producer SHOULD emit `ended` once per span and no lifecycle event for the
  span after it. A producer that took over and can't tell whether `ended` was
  already emitted MAY emit it again.

The heartbeat interval, and the time after which a consumer treats a span as
abandoned, aren't defined by these conventions; they're up to the
instrumentation and the consumer. They SHOULD be configured so that the time
after which a consumer treats a span as abandoned is longer than the heartbeat
interval.

The span type is given by the event name, and the span kind is the one its span
definition specifies: `SERVER` for pipeline runs and `INTERNAL` for pipeline
task runs. The pipeline run's identity (`cicd.pipeline.name`,
`cicd.pipeline.run.id`) comes from the Resource, through the `cicd.pipeline` and
`cicd.pipeline.run` [entities](/docs/resource/cicd.md), as it does for the span.

A CI/CD controller can restart while a pipeline run is running. So that it can
take over the span's lifecycle events, the producer saves the following when the
span starts, in storage that survives a restart, and keeps it up to date while
the span runs: the span context (trace ID, span ID, trace flags and
TraceState), the span's name, parent span ID, parent origin and start time, and
the attributes that `ended` requires. It stores the start time with the same
precision as the `started` timestamp, so that `cicd.span.start_time` on `ended`
matches it. After a restart, the new process reads this back and emits
`progress` and `ended` itself.

After a takeover, the producer sets `cicd.span.parent.id` on `ended` only to the
parent span ID that the span started with, and leaves it out if it didn't store
it. `otel.span.parent.origin` MUST be `none` exactly when the span has no
parent; after a takeover, the producer sets it only to the origin that the span
started with, and leaves it out otherwise. Consumers then keep the parent and
its origin from `started`, because a missing key never removes a value (see
[Merge rules](#merge-rules)).

Once a producer emitted `started` for a span, the producer that ends the span
MUST emit `ended`, also after a takeover. `ended` carries every span attribute
that its producer knows; attributes that only the previous producer knew are
kept from earlier events.

## Rebuilding spans

### Merge rules

A consumer builds a span by merging all lifecycle events that share a trace ID
and span ID. A consumer drops events without a trace context and SHOULD report
them. The span's fields are carried as follows. "Required" means the
event MUST carry the field, "recommended" that it SHOULD carry it, "if …" that
it carries it when the condition holds, "always" that the event itself gives
it, and "-" that the event doesn't carry it.

| Span field | Carried by | `started` | `progress` | `ended` |
| --- | --- | --- | --- | --- |
| Trace ID, span ID, trace flags | the event's trace context | required | required | required |
| Span type and kind | the event name (the kind comes from the span definition) | always | always | always |
| Name | `cicd.span.name` | required | if changed | required |
| Parent span ID | `cicd.span.parent.id` | if the span has a parent | - | if the span has a parent and the producer knows it |
| Parent origin (`IsParentRemote`) | `otel.span.parent.origin` | recommended | - | recommended |
| TraceState | `cicd.span.trace_state` | if not empty | - | if not empty |
| Start time | the event timestamp (`started`), `cicd.span.start_time` (`ended`) | required | - | required |
| End time | the event timestamp | - | - | required |
| Status | `otel.status_code`, `otel.status_description` | - | - | if set |
| Span attributes | the other event attributes, with the same keys and values as on the span | some | the changed ones | all it knows |

The `cicd.span.*`, `otel.span.parent.origin`, `otel.status_code` and
`otel.status_description` attributes set the span fields above; they are not
added as span attributes. Neither is `cicd.pipeline.run.state`: it reports the
live state of a pipeline run on `started` and `progress` events, and it isn't
added to the rebuilt span.

1. **Fixed fields** are set when the span starts and can't change: trace ID,
   span ID, trace flags, parent span ID (`cicd.span.parent.id`), parent origin
   (`otel.span.parent.origin`), span type (given by the event name), span kind
   (from the span definition), start time and TraceState
   (`cicd.span.trace_state`). Every event that carries one of
   them MUST carry the same value. If any of them except the trace ID and span
   ID, which identify the span, differ anyway, the consumer merges them like
   changeable fields (rule 2) and SHOULD report the inconsistency, for example
   in its own logs.
2. **Changeable fields** are the span name (`cicd.span.name`) and the span
   attributes. They are merged per key: the value from the event with the later
   timestamp wins. If two events with the same timestamp disagree on a key, the
   consumer keeps the value it received first, so receiving an event again
   doesn't change the result (rule 5). `ended` settles every key it carries
   (rule 4).
3. **Nothing is removed.** A key missing from an event means "unchanged or
   unknown", never "removed".
4. **`ended` is final.** Its values win over those of every `started` and
   `progress` event, whatever their timestamps and the order in which the events
   arrive. The span's status and end time come only from `ended`, except for an
   abandoned span (see [Late and missing events](#late-and-missing-events)). The
   first `ended` event that a consumer receives for a span is final: further
   `ended` events for the span that differ from it are ignored, and the consumer
   SHOULD report them. An `ended` event differs if it has a different timestamp,
   or a
   different value for a key that the kept `ended` values carry: those of the
   first `ended` and the keys that later ones added. When comparing, the status
   counts as carried even without `otel.status_code`, as `UNSET`. A later
   `ended` that doesn't differ adds the keys that those lack.
5. **Merging is idempotent.** Receiving the same event twice, for example after
   an export retry, doesn't change the result.

The table shows what rules 1 to 4 mean for an `ended` event:

| `ended` compared to `started` and `progress` events | Result |
| --- | --- |
| carries more attributes | they are added |
| carries fewer attributes | the earlier ones are kept |
| carries a different value | the value from `ended` is used |
| carries a different fixed field | the value from `ended` is used, and the consumer SHOULD report the inconsistency |
| differs from an `ended` already received | it is ignored, and the consumer SHOULD report it |
| adds keys to an `ended` already received, without differing | the new keys are added |

A rebuilt span gets the Resource and instrumentation scope of the first `ended`
event the consumer received for it, like its other fields (rule 4); without
`ended`, those of the event with the latest timestamp. After a takeover, that's
the Resource of the process that ended the span.

If no event gives the start time, because neither `started` nor `ended` arrived,
the consumer uses the earliest event timestamp and SHOULD report it. If no event
gives the span name, for example because only heartbeats arrived, the consumer
uses the span type given by the event name, `cicd.server.pipeline.run` or
`cicd.pipeline.task`, as a low-cardinality name and SHOULD report it. A consumer
ignores a `cicd.span.*` or `otel.span.parent.origin` attribute with an invalid
value, for example a `cicd.span.parent.id` that isn't 16 hexadecimal characters,
SHOULD report it, and merges the rest of the event. A start time after the end
time SHOULD be reported; the consumer keeps both.

### Late and missing events

A consumer MAY wait for a grace period after `ended` arrives before it emits
the span, so that events delayed in transit, for example by an export retry,
are still merged. The grace period is up to the consumer's configuration.

Events that arrive after the span was emitted are dropped, and the consumer
SHOULD report them. If the span was emitted after `ended`, they can only lose
attributes, the parent span ID or the parent origin, that `ended` didn't carry
(rule 4). A consumer SHOULD remember the trace ID and span ID of each span it
emitted for long enough that a late event can't start a second span for it,
and SHOULD extend that time with each late event it drops, so that a producer
that keeps sending heartbeats can't split the span either.

If `ended` doesn't arrive, for example because the producer stopped and no
takeover followed, a consumer can stop waiting and emit the span without it, as
an abandoned span. How long to wait is up to the consumer's configuration (see
[Emitting the events](#emitting-the-events)). The consumer measures that time
on its own clock, from the last lifecycle event it received for the span,
because producers' clocks can differ. That clock keeps running while the
consumer is down: after an outage longer than the abandonment time, it emits
every open span as abandoned, and their real `ended` events are dropped as
late. The abandonment time SHOULD therefore be well above the expected outages
and export delays.

A consumer SHOULD end an abandoned span at the time it declared it abandoned,
and set its status to `Error` with a description that says no `ended` arrived,
for example `no ended event within 30m`. If no earlier event carried
`error.type`, the consumer SHOULD set it to `abandoned`, as [Recording
errors](/docs/general/recording-errors.md#recording-errors-on-spans) recommends
for spans with an error status. The consumer keeps a `cicd.pipeline.result` or
`cicd.pipeline.task.run.result` that an earlier event carried, and MUST NOT add
one otherwise, because the result isn't known. A late `ended` for an abandoned
span is lost.

A pipeline run span that a restarted controller re-creates has a new span ID,
so it's a separate span. The original span is abandoned, and its earlier
pipeline task run spans keep it as their parent.

### What a rebuilt span lacks

No lifecycle event carries the span's events, links or dropped attribute, event
and link counts, so a span rebuilt from the lifecycle events doesn't have them.

The trace API can't read a span back, so instrumentation that creates the span
through it puts only what it set or remembered on `ended`. Attributes that other
code set on the span, for example the application or other instrumentation, are
missing, and `ended` can carry attributes, or full values, that span limits
dropped or truncated on the span. A producer built as an SDK `SpanProcessor` can
read the span at any time, so it can carry these attributes on lifecycle events,
but it isn't notified of changes. It can instead compare the span with what it
last reported at each heartbeat interval: if the span changed, it emits
`progress` with the changes, otherwise a heartbeat without attributes. The span
processor operations for span changes proposed in
[spec#5002](https://github.com/open-telemetry/opentelemetry-specification/issues/5002)
would let it emit `progress` as soon as the span changes.

Building a span from `ended` alone gives the same span as merging all of its
events, with two exceptions: `ended` can lack the parent origin, which is only
recommended, and after a takeover it can lack attributes and the parent span ID
that only earlier events carried. An abandoned span also lacks its result
(`cicd.pipeline.result` or `cicd.pipeline.task.run.result`), which the span
definitions require, unless an earlier event carried it.

### Export and duplicates

Because the span is still exported as usual, a deployment that also rebuilds
spans from the lifecycle events gets each of these spans twice. Deployments that
rebuild spans from the lifecycle events SHOULD drop the normally exported span of
the same span type, unless they need the span fields that no lifecycle event
carries, or attributes set by other code (see
[What a rebuilt span lacks](#what-a-rebuilt-span-lacks)). Only drop
spans for which lifecycle events are emitted, for example by selecting the
instrumentation scope of the instrumentation that emits them, so that spans from
other instrumentation aren't lost. Rebuilt spans carry the same instrumentation
scope, so the filter has to sit in the pipeline that receives the exported
spans, not after the component that rebuilds spans. The trace SDK specification
has no built-in span filter, so this is a configuration choice, for example:

- a custom `SpanProcessor` in the SDK that doesn't forward `OnEnd` to the
  exporting span processor for these spans;
- the [Collector `filter` processor](https://github.com/open-telemetry/opentelemetry-collector-contrib/tree/main/processor/filterprocessor),
  dropping these spans from the trace pipeline.

To rebuild a span with everything its earlier events carried, a consumer needs
all of its lifecycle events. Deployments that run several consumer instances
route all events of a span to the same instance, for example by load-balancing
on the trace ID or the span ID. A consumer that keeps state and retries its
export can deliver a rebuilt span more than once, with the same trace ID and
span ID, so backends need to tolerate such duplicates.

Deployments that don't rebuild spans keep the exported span, and can use the
lifecycle events as the live status of running pipeline runs and task runs.

Severity is the opt-in mechanism for the lifecycle events. If no minimum severity
is configured, the events are exported. Deployments that don't want them set a
minimum severity above DEBUG, for example in the Logs SDK configuration or with
the Collector `filter` processor. Deployments that rebuild spans or show live
status keep DEBUG events, and can limit that to the instrumentation scope that
emits the lifecycle events.

## Pipeline run events

### Pipeline run started

<!-- semconv event.cicd.server.pipeline.run.started -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

**Status:** ![Development](https://img.shields.io/badge/-development-blue)

The event name MUST be `cicd.server.pipeline.run.started`.

Reports that a CI/CD pipeline run span has started.

The event's trace context (TraceId, SpanId and TraceFlags) MUST be the
span's. Its timestamp MUST be the span's start time.

The event SHOULD only be emitted for sampled spans. Instrumentations
SHOULD set the severity to DEBUG (severity number 5) when recording this
event.

Besides the attributes listed below, the event MAY carry the span's other
attributes, with the same keys and values as on the span.

`cicd.pipeline.run.state` reports the initial live state of the pipeline
run; it isn't a span attribute.

The pipeline run's identity comes from the Resource (the `cicd.pipeline`
and `cicd.pipeline.run` [entities](/docs/resource/cicd.md)), as it does
for the span.

See the [merge rules](/docs/cicd/cicd-events.md#merge-rules) for how
consumers combine the lifecycle events of a span.

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`cicd.span.name`](/docs/registry/cicd/README.md#cicd.span.name) | ![Development](https://img.shields.io/badge/-development-blue) | `Required` | string | The name of the span that a CI/CD span lifecycle event reports on. | `RUN Build and Test`; `Go Build` |
| [`cicd.span.parent.id`](/docs/registry/cicd/README.md#cicd.span.parent.id) | ![Development](https://img.shields.io/badge/-development-blue) | `Conditionally Required` If the span has a parent. | string | The span ID of the parent of the span that a CI/CD span lifecycle event reports on, as 16 lowercase hex characters. | `b7ad6b7169203331` |
| [`cicd.span.trace_state`](/docs/registry/cicd/README.md#cicd.span.trace_state) | ![Development](https://img.shields.io/badge/-development-blue) | `Conditionally Required` If the span's TraceState is not empty. | string | The W3C `tracestate` of the span that a CI/CD span lifecycle event reports on, in header format. | `ot=th:8` |
| [`cicd.pipeline.run.state`](/docs/registry/cicd/README.md#cicd.pipeline.run.state) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The pipeline run goes through these states during its lifecycle. | `pending`; `executing`; `finalizing` [(see more)](#cicd-pipeline-run-state-values) |
| [`otel.span.parent.origin`](/docs/registry/otel/README.md#otel.span.parent.origin) | ![Development](https://img.shields.io/badge/-development-blue) | `Recommended` | string | Determines whether the span has a parent span, and if so, [whether it is a remote parent](https://opentelemetry.io/docs/specs/otel/trace/api/#isremote) | `none`; `local`; `remote` [(see more)](#otel-span-parent-origin-values) |
| [`cicd.pipeline.action.name`](/docs/registry/cicd/README.md#cicd.pipeline.action.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Opt-In` | string | The kind of action a pipeline run is performing. | `BUILD`; `RUN`; `SYNC` [(see more)](#cicd-pipeline-action-name-values) |

---

<a id="cicd-pipeline-action-name-values"></a>

`cicd.pipeline.action.name` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `BUILD` | The pipeline run is executing a build. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `RUN` | The pipeline run is executing. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `SYNC` | The pipeline run is executing a sync. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

---

<a id="cicd-pipeline-run-state-values"></a>

`cicd.pipeline.run.state` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `executing` | The executing state spans the execution of any run tasks (eg. build, test). | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `finalizing` | The finalizing state spans from when the run has finished executing (eg. cleanup of run resources). | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `pending` | The run pending state spans from the event triggering the pipeline run until the execution of the run starts (eg. time spent in a queue, provisioning agents, creating run resources). | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

---

<a id="otel-span-parent-origin-values"></a>

`otel.span.parent.origin` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `local` | The span has a parent and the parent's span context [isRemote()](https://opentelemetry.io/docs/specs/otel/trace/api/#isremote) is false | ![Development](https://img.shields.io/badge/-development-blue) |
| `none` | The span does not have a parent, it is a root span | ![Development](https://img.shields.io/badge/-development-blue) |
| `remote` | The span has a parent and the parent's span context [isRemote()](https://opentelemetry.io/docs/specs/otel/trace/api/#isremote) is true | ![Development](https://img.shields.io/badge/-development-blue) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Pipeline run progress

<!-- semconv event.cicd.server.pipeline.run.progress -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

**Status:** ![Development](https://img.shields.io/badge/-development-blue)

The event name MUST be `cicd.server.pipeline.run.progress`.

Reports that a CI/CD pipeline run span is still running, and what changed since the previous lifecycle event for the same span.

The event's trace context (TraceId, SpanId and TraceFlags) MUST be the
span's. Its timestamp MUST be set to the time the event was emitted. It
SHOULD be later than the timestamp of the previous lifecycle event for
the same span.

It SHOULD be emitted when the span changes, and as a heartbeat without
attributes when no lifecycle event was emitted for the span during the
heartbeat interval. The event SHOULD only be emitted for sampled spans.
Instrumentations SHOULD set the severity to DEBUG (severity number 5) when
recording this event.

The event SHOULD carry only what changed since the previous lifecycle
event for the same span, including span attributes not listed below, and
MAY repeat unchanged values, for example after the producer restarted. A
heartbeat carries no attributes. A missing attribute means unchanged or
unknown, never removed.

`cicd.pipeline.run.state` is not a span attribute: it reports the live
state of the pipeline run, and consumers don't add it to the rebuilt span.

The pipeline run's identity comes from the Resource (the `cicd.pipeline`
and `cicd.pipeline.run` [entities](/docs/resource/cicd.md)), as it does
for the span.

See the [merge rules](/docs/cicd/cicd-events.md#merge-rules) for how
consumers combine the lifecycle events of a span.

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`cicd.pipeline.run.state`](/docs/registry/cicd/README.md#cicd.pipeline.run.state) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Conditionally Required` [1] | string | The pipeline run goes through these states during its lifecycle. | `pending`; `executing`; `finalizing` [(see more)](#cicd-pipeline-run-state-values) |
| [`cicd.span.name`](/docs/registry/cicd/README.md#cicd.span.name) | ![Development](https://img.shields.io/badge/-development-blue) | `Conditionally Required` [2] | string | The name of the span that a CI/CD span lifecycle event reports on. | `RUN Build and Test`; `Go Build` |

**[1] `cicd.pipeline.run.state`:** If the pipeline run state changed since the previous lifecycle event for the same span.

**[2] `cicd.span.name`:** If the span name changed since the previous lifecycle event for the same span.

---

<a id="cicd-pipeline-run-state-values"></a>

`cicd.pipeline.run.state` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `executing` | The executing state spans the execution of any run tasks (eg. build, test). | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `finalizing` | The finalizing state spans from when the run has finished executing (eg. cleanup of run resources). | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `pending` | The run pending state spans from the event triggering the pipeline run until the execution of the run starts (eg. time spent in a queue, provisioning agents, creating run resources). | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Pipeline run ended

<!-- semconv event.cicd.server.pipeline.run.ended -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

**Status:** ![Development](https://img.shields.io/badge/-development-blue)

The event name MUST be `cicd.server.pipeline.run.ended`.

Reports that a CI/CD pipeline run span has ended, and carries its final name, attributes and status.

The event's trace context (TraceId, SpanId and TraceFlags) MUST be the
span's. Its timestamp MUST be the span's end time. Once `started` was
emitted for the span, the producer that ends the span MUST emit this
event, also after a takeover.

The event SHOULD only be emitted for sampled spans. Instrumentations
SHOULD set the severity to DEBUG (severity number 5) when recording this
event, also if `otel.status_code` is `ERROR`, so that a minimum severity
keeps or drops all lifecycle events of a span together.
[Recording errors](/docs/general/recording-errors.md) defines when the
span status is `Error`.

The event MUST carry every span attribute that the producer knows, with
the same keys and values as on the span, so that a consumer can build the
span from this event alone, except that after a takeover it can lack what
only earlier events carried (see
[What a rebuilt span lacks](/docs/cicd/cicd-events.md#what-a-rebuilt-span-lacks)).
A producer that doesn't hold the SDK span (for example,
a CI/CD controller that restarted while the pipeline run was running) MUST
still provide the attributes required below, and might not know the span's
other attributes that were set before it took over. Consumers keep those
from earlier lifecycle events of the same span. Even if the parent span
was re-created after the restart, such a producer MUST NOT set
`cicd.span.parent.id` to any other value than the parent span ID the span
started with. `otel.span.parent.origin` MUST be `none` exactly when the
span has no parent; such a producer sets it only to the origin that the
span started with, and leaves it out otherwise.

The pipeline run's identity comes from the Resource (the `cicd.pipeline`
and `cicd.pipeline.run` [entities](/docs/resource/cicd.md)), as it does
for the span.

See the [merge rules](/docs/cicd/cicd-events.md#merge-rules) for how
consumers combine the lifecycle events of a span.

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`cicd.pipeline.result`](/docs/registry/cicd/README.md#cicd.pipeline.result) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Required` | string | The result of a pipeline run. | `success`; `failure`; `timeout`; `skip` [(see more)](#cicd-pipeline-result-values) |
| [`cicd.span.name`](/docs/registry/cicd/README.md#cicd.span.name) | ![Development](https://img.shields.io/badge/-development-blue) | `Required` | string | The name of the span that a CI/CD span lifecycle event reports on. | `RUN Build and Test`; `Go Build` |
| [`cicd.span.start_time`](/docs/registry/cicd/README.md#cicd.span.start_time) | ![Development](https://img.shields.io/badge/-development-blue) | `Required` | int | The start time of the span that a CI/CD span lifecycle event reports on, in nanoseconds since the UNIX epoch. [1] | `1763000000000000000` |
| [`cicd.pipeline.action.name`](/docs/registry/cicd/README.md#cicd.pipeline.action.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Conditionally Required` If set on the span and known to the producer. | string | The kind of action a pipeline run is performing. | `BUILD`; `RUN`; `SYNC` [(see more)](#cicd-pipeline-action-name-values) |
| [`cicd.span.parent.id`](/docs/registry/cicd/README.md#cicd.span.parent.id) | ![Development](https://img.shields.io/badge/-development-blue) | `Conditionally Required` [2] | string | The span ID of the parent of the span that a CI/CD span lifecycle event reports on, as 16 lowercase hex characters. | `b7ad6b7169203331` |
| [`cicd.span.trace_state`](/docs/registry/cicd/README.md#cicd.span.trace_state) | ![Development](https://img.shields.io/badge/-development-blue) | `Conditionally Required` If the span's TraceState is not empty. | string | The W3C `tracestate` of the span that a CI/CD span lifecycle event reports on, in header format. | `ot=th:8` |
| [`error.type`](/docs/registry/error/README.md#error.type) | ![Stable](https://img.shields.io/badge/-stable-lightgreen) | `Conditionally Required` if the pipeline result is `failure` or `error` | string | Describes a class of error the operation ended with. [3] | `timeout`; `java.net.UnknownHostException`; `server_certificate_invalid`; `500` |
| [`otel.status_code`](/docs/registry/otel/README.md#otel.status_code) | ![Stable](https://img.shields.io/badge/-stable-lightgreen) | `Conditionally Required` If the span status is not `UNSET`. | string | Name of the code, either "OK" or "ERROR". MUST NOT be set if the status code is UNSET. | `OK`; `ERROR` [(see more)](#otel-status-code-values) |
| [`otel.status_description`](/docs/registry/otel/README.md#otel.status_description) | ![Stable](https://img.shields.io/badge/-stable-lightgreen) | `Conditionally Required` [4] | string | Description of the Status if it has a value, otherwise not set. | `resource not found` |
| [`otel.span.parent.origin`](/docs/registry/otel/README.md#otel.span.parent.origin) | ![Development](https://img.shields.io/badge/-development-blue) | `Recommended` | string | Determines whether the span has a parent span, and if so, [whether it is a remote parent](https://opentelemetry.io/docs/specs/otel/trace/api/#isremote) | `none`; `local`; `remote` [(see more)](#otel-span-parent-origin-values) |

**[1] `cicd.span.start_time`:** It carries the span's [`StartTimestamp`](https://opentelemetry.io/docs/specs/otel/trace/data-model/#field-starttimestamp), so it uses the same representation, nanoseconds since the UNIX epoch, instead of an ISO 8601 string.

**[2] `cicd.span.parent.id`:** If the span has a parent and the producer knows the parent span ID the span started with.

**[3] `error.type`:** The `error.type` SHOULD be predictable, and SHOULD have low cardinality.

When `error.type` is set to a type (e.g., an exception type), its
canonical class name identifying the type within the artifact SHOULD be used.

If the recorded error type is a wrapper that is not meaningful for
failure classification, instrumentation MAY use the type of the inner
error instead. For example, in Go, errors created with `fmt.Errorf`
using `%w` MAY be unwrapped when the wrapper type does not help
classify the failure.

Instrumentations SHOULD document the list of errors they report.

The cardinality of `error.type` within one instrumentation library SHOULD be low.
Telemetry consumers that aggregate data from multiple instrumentation libraries and applications
should be prepared for `error.type` to have high cardinality at query time when no
additional filters are applied.

If the operation has completed successfully, instrumentations SHOULD NOT set `error.type`.

If a specific domain defines its own set of error identifiers (such as HTTP or RPC status codes),
it's RECOMMENDED to:

- Use a domain-specific attribute
- Set `error.type` to capture all errors, regardless of whether they are defined within the domain-specific set or not.

**[4] `otel.status_description`:** If the span status code is `ERROR` and the status has a description.

---

<a id="cicd-pipeline-action-name-values"></a>

`cicd.pipeline.action.name` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `BUILD` | The pipeline run is executing a build. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `RUN` | The pipeline run is executing. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `SYNC` | The pipeline run is executing a sync. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

---

<a id="cicd-pipeline-result-values"></a>

`cicd.pipeline.result` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `cancellation` | The pipeline run was cancelled, eg. by a user manually cancelling the pipeline run. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `error` | The pipeline run failed due to an error in the CI/CD system, eg. due to the worker being killed. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `failure` | The pipeline run did not finish successfully, eg. due to a compile error or a failing test. Such failures are usually detected by non-zero exit codes of the tools executed in the pipeline run. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `skip` | The pipeline run was skipped, eg. due to a precondition not being met. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `success` | The pipeline run finished successfully. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `timeout` | A timeout caused the pipeline run to be interrupted. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

---

<a id="otel-span-parent-origin-values"></a>

`otel.span.parent.origin` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `local` | The span has a parent and the parent's span context [isRemote()](https://opentelemetry.io/docs/specs/otel/trace/api/#isremote) is false | ![Development](https://img.shields.io/badge/-development-blue) |
| `none` | The span does not have a parent, it is a root span | ![Development](https://img.shields.io/badge/-development-blue) |
| `remote` | The span has a parent and the parent's span context [isRemote()](https://opentelemetry.io/docs/specs/otel/trace/api/#isremote) is true | ![Development](https://img.shields.io/badge/-development-blue) |

---

<a id="otel-status-code-values"></a>

`otel.status_code` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `ERROR` | The operation contains an error. | ![Stable](https://img.shields.io/badge/-stable-lightgreen) |
| `OK` | The operation has been validated by an Application developer or Operator to have completed successfully. | ![Stable](https://img.shields.io/badge/-stable-lightgreen) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

## Pipeline task run events

### Pipeline task run started

<!-- semconv event.cicd.pipeline.task.started -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

**Status:** ![Development](https://img.shields.io/badge/-development-blue)

The event name MUST be `cicd.pipeline.task.started`.

Reports that a CI/CD pipeline task run span has started.

The event's trace context (TraceId, SpanId and TraceFlags) MUST be the
span's. Its timestamp MUST be the span's start time.

The event SHOULD only be emitted for sampled spans. Instrumentations
SHOULD set the severity to DEBUG (severity number 5) when recording this
event.

Besides the attributes listed below, the event MAY carry the span's other
attributes, with the same keys and values as on the span.

The pipeline run's identity comes from the Resource (the `cicd.pipeline`
and `cicd.pipeline.run` [entities](/docs/resource/cicd.md)), as it does
for the span. The task run's identity comes from the attributes below.

See the [merge rules](/docs/cicd/cicd-events.md#merge-rules) for how
consumers combine the lifecycle events of a span.

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`cicd.pipeline.task.name`](/docs/registry/cicd/README.md#cicd.pipeline.task.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Required` | string | The human readable name of a task within a pipeline. Task here most closely aligns with a [computing process](https://wikipedia.org/wiki/Pipeline_(computing)) in a pipeline. Other terms for tasks include commands, steps, and procedures. | `Run GoLang Linter`; `Go Build`; `go-test`; `deploy_binary` |
| [`cicd.pipeline.task.run.id`](/docs/registry/cicd/README.md#cicd.pipeline.task.run.id) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Required` | string | The unique identifier of a task run within a pipeline. [1] | `12097` |
| [`cicd.pipeline.task.run.url.full`](/docs/registry/cicd/README.md#cicd.pipeline.task.run.url.full) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Required` | string | The [URL](https://wikipedia.org/wiki/URL) of the pipeline task run, providing the complete address in order to locate and identify the pipeline task run. | `https://github.com/open-telemetry/semantic-conventions/actions/runs/9753949763/job/26920038674?pr=1075` |
| [`cicd.span.name`](/docs/registry/cicd/README.md#cicd.span.name) | ![Development](https://img.shields.io/badge/-development-blue) | `Required` | string | The name of the span that a CI/CD span lifecycle event reports on. | `RUN Build and Test`; `Go Build` |
| [`cicd.span.parent.id`](/docs/registry/cicd/README.md#cicd.span.parent.id) | ![Development](https://img.shields.io/badge/-development-blue) | `Conditionally Required` If the span has a parent. | string | The span ID of the parent of the span that a CI/CD span lifecycle event reports on, as 16 lowercase hex characters. | `b7ad6b7169203331` |
| [`cicd.span.trace_state`](/docs/registry/cicd/README.md#cicd.span.trace_state) | ![Development](https://img.shields.io/badge/-development-blue) | `Conditionally Required` If the span's TraceState is not empty. | string | The W3C `tracestate` of the span that a CI/CD span lifecycle event reports on, in header format. | `ot=th:8` |
| [`otel.span.parent.origin`](/docs/registry/otel/README.md#otel.span.parent.origin) | ![Development](https://img.shields.io/badge/-development-blue) | `Recommended` | string | Determines whether the span has a parent span, and if so, [whether it is a remote parent](https://opentelemetry.io/docs/specs/otel/trace/api/#isremote) | `none`; `local`; `remote` [(see more)](#otel-span-parent-origin-values) |

**[1] `cicd.pipeline.task.run.id`:** For a given pipeline run and task, the `cicd.pipeline.task.run.id` MUST be unique within that run. For the same task across different runs of the same pipeline, the `cicd.pipeline.task.run.id` MAY remain the same, enabling correlation of `cicd.pipeline.task.run.result` values across multiple pipeline runs.

---

<a id="otel-span-parent-origin-values"></a>

`otel.span.parent.origin` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `local` | The span has a parent and the parent's span context [isRemote()](https://opentelemetry.io/docs/specs/otel/trace/api/#isremote) is false | ![Development](https://img.shields.io/badge/-development-blue) |
| `none` | The span does not have a parent, it is a root span | ![Development](https://img.shields.io/badge/-development-blue) |
| `remote` | The span has a parent and the parent's span context [isRemote()](https://opentelemetry.io/docs/specs/otel/trace/api/#isremote) is true | ![Development](https://img.shields.io/badge/-development-blue) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Pipeline task run progress

<!-- semconv event.cicd.pipeline.task.progress -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

**Status:** ![Development](https://img.shields.io/badge/-development-blue)

The event name MUST be `cicd.pipeline.task.progress`.

Reports that a CI/CD pipeline task run span is still running, and what changed since the previous lifecycle event for the same span.

The event's trace context (TraceId, SpanId and TraceFlags) MUST be the
span's. Its timestamp MUST be set to the time the event was emitted. It
SHOULD be later than the timestamp of the previous lifecycle event for
the same span.

It SHOULD be emitted when the span changes, and as a heartbeat without
attributes when no lifecycle event was emitted for the span during the
heartbeat interval. The event SHOULD only be emitted for sampled spans.
Instrumentations SHOULD set the severity to DEBUG (severity number 5) when
recording this event.

The event SHOULD carry only what changed since the previous lifecycle
event for the same span, including span attributes not listed below, and
MAY repeat unchanged values, for example after the producer restarted. A
heartbeat carries no attributes. A missing attribute means unchanged or
unknown, never removed.

The pipeline run's identity comes from the Resource (the `cicd.pipeline`
and `cicd.pipeline.run` [entities](/docs/resource/cicd.md)), as it does
for the span. The task run's identity comes from the task attributes on
`started` and `ended`.

See the [merge rules](/docs/cicd/cicd-events.md#merge-rules) for how
consumers combine the lifecycle events of a span.

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`cicd.span.name`](/docs/registry/cicd/README.md#cicd.span.name) | ![Development](https://img.shields.io/badge/-development-blue) | `Conditionally Required` [1] | string | The name of the span that a CI/CD span lifecycle event reports on. | `RUN Build and Test`; `Go Build` |

**[1] `cicd.span.name`:** If the span name changed since the previous lifecycle event for the same span.

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Pipeline task run ended

<!-- semconv event.cicd.pipeline.task.ended -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

**Status:** ![Development](https://img.shields.io/badge/-development-blue)

The event name MUST be `cicd.pipeline.task.ended`.

Reports that a CI/CD pipeline task run span has ended, and carries its final name, attributes and status.

The event's trace context (TraceId, SpanId and TraceFlags) MUST be the
span's. Its timestamp MUST be the span's end time. Once `started` was
emitted for the span, the producer that ends the span MUST emit this
event, also after a takeover.

The event SHOULD only be emitted for sampled spans. Instrumentations
SHOULD set the severity to DEBUG (severity number 5) when recording this
event, also if `otel.status_code` is `ERROR`, so that a minimum severity
keeps or drops all lifecycle events of a span together.
[Recording errors](/docs/general/recording-errors.md) defines when the
span status is `Error`.

The event MUST carry every span attribute that the producer knows, with
the same keys and values as on the span, so that a consumer can build the
span from this event alone, except that after a takeover it can lack what
only earlier events carried (see
[What a rebuilt span lacks](/docs/cicd/cicd-events.md#what-a-rebuilt-span-lacks)).
A producer that doesn't hold the SDK span (for example,
a CI/CD controller that restarted while the task run was running) MUST
still provide the attributes required below, and might not know the span's
other attributes that were set before it took over. Consumers keep those
from earlier lifecycle events of the same span. Even if the parent span
was re-created after the restart, such a producer MUST NOT set
`cicd.span.parent.id` to any other value than the parent span ID the span
started with. `otel.span.parent.origin` MUST be `none` exactly when the
span has no parent; such a producer sets it only to the origin that the
span started with, and leaves it out otherwise.

The pipeline run's identity comes from the Resource (the `cicd.pipeline`
and `cicd.pipeline.run` [entities](/docs/resource/cicd.md)), as it does
for the span. The task run's identity comes from the attributes below.

See the [merge rules](/docs/cicd/cicd-events.md#merge-rules) for how
consumers combine the lifecycle events of a span.

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`cicd.pipeline.task.name`](/docs/registry/cicd/README.md#cicd.pipeline.task.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Required` | string | The human readable name of a task within a pipeline. Task here most closely aligns with a [computing process](https://wikipedia.org/wiki/Pipeline_(computing)) in a pipeline. Other terms for tasks include commands, steps, and procedures. | `Run GoLang Linter`; `Go Build`; `go-test`; `deploy_binary` |
| [`cicd.pipeline.task.run.id`](/docs/registry/cicd/README.md#cicd.pipeline.task.run.id) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Required` | string | The unique identifier of a task run within a pipeline. [1] | `12097` |
| [`cicd.pipeline.task.run.result`](/docs/registry/cicd/README.md#cicd.pipeline.task.run.result) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Required` | string | The result of a task run. | `success`; `failure`; `timeout`; `skip` [(see more)](#cicd-pipeline-task-run-result-values) |
| [`cicd.pipeline.task.run.url.full`](/docs/registry/cicd/README.md#cicd.pipeline.task.run.url.full) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Required` | string | The [URL](https://wikipedia.org/wiki/URL) of the pipeline task run, providing the complete address in order to locate and identify the pipeline task run. | `https://github.com/open-telemetry/semantic-conventions/actions/runs/9753949763/job/26920038674?pr=1075` |
| [`cicd.span.name`](/docs/registry/cicd/README.md#cicd.span.name) | ![Development](https://img.shields.io/badge/-development-blue) | `Required` | string | The name of the span that a CI/CD span lifecycle event reports on. | `RUN Build and Test`; `Go Build` |
| [`cicd.span.start_time`](/docs/registry/cicd/README.md#cicd.span.start_time) | ![Development](https://img.shields.io/badge/-development-blue) | `Required` | int | The start time of the span that a CI/CD span lifecycle event reports on, in nanoseconds since the UNIX epoch. [2] | `1763000000000000000` |
| [`cicd.span.parent.id`](/docs/registry/cicd/README.md#cicd.span.parent.id) | ![Development](https://img.shields.io/badge/-development-blue) | `Conditionally Required` [3] | string | The span ID of the parent of the span that a CI/CD span lifecycle event reports on, as 16 lowercase hex characters. | `b7ad6b7169203331` |
| [`cicd.span.trace_state`](/docs/registry/cicd/README.md#cicd.span.trace_state) | ![Development](https://img.shields.io/badge/-development-blue) | `Conditionally Required` If the span's TraceState is not empty. | string | The W3C `tracestate` of the span that a CI/CD span lifecycle event reports on, in header format. | `ot=th:8` |
| [`error.type`](/docs/registry/error/README.md#error.type) | ![Stable](https://img.shields.io/badge/-stable-lightgreen) | `Conditionally Required` if the task result is `failure` or `error` | string | Describes a class of error the operation ended with. [4] | `timeout`; `java.net.UnknownHostException`; `server_certificate_invalid`; `500` |
| [`otel.status_code`](/docs/registry/otel/README.md#otel.status_code) | ![Stable](https://img.shields.io/badge/-stable-lightgreen) | `Conditionally Required` If the span status is not `UNSET`. | string | Name of the code, either "OK" or "ERROR". MUST NOT be set if the status code is UNSET. | `OK`; `ERROR` [(see more)](#otel-status-code-values) |
| [`otel.status_description`](/docs/registry/otel/README.md#otel.status_description) | ![Stable](https://img.shields.io/badge/-stable-lightgreen) | `Conditionally Required` [5] | string | Description of the Status if it has a value, otherwise not set. | `resource not found` |
| [`otel.span.parent.origin`](/docs/registry/otel/README.md#otel.span.parent.origin) | ![Development](https://img.shields.io/badge/-development-blue) | `Recommended` | string | Determines whether the span has a parent span, and if so, [whether it is a remote parent](https://opentelemetry.io/docs/specs/otel/trace/api/#isremote) | `none`; `local`; `remote` [(see more)](#otel-span-parent-origin-values) |

**[1] `cicd.pipeline.task.run.id`:** For a given pipeline run and task, the `cicd.pipeline.task.run.id` MUST be unique within that run. For the same task across different runs of the same pipeline, the `cicd.pipeline.task.run.id` MAY remain the same, enabling correlation of `cicd.pipeline.task.run.result` values across multiple pipeline runs.

**[2] `cicd.span.start_time`:** It carries the span's [`StartTimestamp`](https://opentelemetry.io/docs/specs/otel/trace/data-model/#field-starttimestamp), so it uses the same representation, nanoseconds since the UNIX epoch, instead of an ISO 8601 string.

**[3] `cicd.span.parent.id`:** If the span has a parent and the producer knows the parent span ID the span started with.

**[4] `error.type`:** The `error.type` SHOULD be predictable, and SHOULD have low cardinality.

When `error.type` is set to a type (e.g., an exception type), its
canonical class name identifying the type within the artifact SHOULD be used.

If the recorded error type is a wrapper that is not meaningful for
failure classification, instrumentation MAY use the type of the inner
error instead. For example, in Go, errors created with `fmt.Errorf`
using `%w` MAY be unwrapped when the wrapper type does not help
classify the failure.

Instrumentations SHOULD document the list of errors they report.

The cardinality of `error.type` within one instrumentation library SHOULD be low.
Telemetry consumers that aggregate data from multiple instrumentation libraries and applications
should be prepared for `error.type` to have high cardinality at query time when no
additional filters are applied.

If the operation has completed successfully, instrumentations SHOULD NOT set `error.type`.

If a specific domain defines its own set of error identifiers (such as HTTP or RPC status codes),
it's RECOMMENDED to:

- Use a domain-specific attribute
- Set `error.type` to capture all errors, regardless of whether they are defined within the domain-specific set or not.

**[5] `otel.status_description`:** If the span status code is `ERROR` and the status has a description.

---

<a id="cicd-pipeline-task-run-result-values"></a>

`cicd.pipeline.task.run.result` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `cancellation` | The task run was cancelled, eg. by a user manually cancelling the task run. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `error` | The task run failed due to an error in the CI/CD system, eg. due to the worker being killed. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `failure` | The task run did not finish successfully, eg. due to a compile error or a failing test. Such failures are usually detected by non-zero exit codes of the tools executed in the task run. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `skip` | The task run was skipped, eg. due to a precondition not being met. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `success` | The task run finished successfully. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `timeout` | A timeout caused the task run to be interrupted. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

---

<a id="otel-span-parent-origin-values"></a>

`otel.span.parent.origin` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `local` | The span has a parent and the parent's span context [isRemote()](https://opentelemetry.io/docs/specs/otel/trace/api/#isremote) is false | ![Development](https://img.shields.io/badge/-development-blue) |
| `none` | The span does not have a parent, it is a root span | ![Development](https://img.shields.io/badge/-development-blue) |
| `remote` | The span has a parent and the parent's span context [isRemote()](https://opentelemetry.io/docs/specs/otel/trace/api/#isremote) is true | ![Development](https://img.shields.io/badge/-development-blue) |

---

<a id="otel-status-code-values"></a>

`otel.status_code` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `ERROR` | The operation contains an error. | ![Stable](https://img.shields.io/badge/-stable-lightgreen) |
| `OK` | The operation has been validated by an Application developer or Operator to have completed successfully. | ![Stable](https://img.shields.io/badge/-stable-lightgreen) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

## Open questions

These lifecycle events are a prototype for the
[span lifecycle events](https://github.com/open-telemetry/semantic-conventions/issues/2133)
discussion. Still open:

- How span events and links are carried.
- Whether `started` should announce the heartbeat interval.
- Rule 2 compares timestamps from different processes after a takeover, but
  [timestamps from different processes don't establish an order](https://opentelemetry.io/docs/specs/otel/trace/data-model/#field-starttimestamp).
  Whether lifecycle events need a sequence number.
- Which `cicd.pipeline.result` and `cicd.pipeline.task.run.result` values set
  the span status to `Error`: the CI/CD span definitions don't say yet, see
  [#4429](https://github.com/open-telemetry/semantic-conventions/issues/4429).
- Whether `progress` should repeat identifying attributes, so that a consumer
  that joins while a span runs can label it.
- Whether a producer should use span processor operations for span changes, as
  proposed in
  [spec#5002](https://github.com/open-telemetry/opentelemetry-specification/issues/5002),
  to emit `progress` for changes made by any code.
- Whether `ended` is still needed when the span itself is also exported, see
  [Why `ended` when the span is exported](#why-ended-when-the-span-is-exported).

[DocumentStatus]: https://opentelemetry.io/docs/specs/otel/document-status/
