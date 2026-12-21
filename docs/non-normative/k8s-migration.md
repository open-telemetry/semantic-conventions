<!--- Hugo front matter used to generate the website version of this page:
linkTitle: K8s migration
--->

# K8s semantic convention stability migration

![note](https://img.shields.io/badge/warning-yellow?style=flat) K8s Semantic Conventions stability is still Wip.
This guide collects the breaking changes along the way so users can be informed in advance about upcoming changes.

Due to the significant number of modifications and the extensive user base
affected by them, existing K8s instrumentations published by
OpenTelemetry are required to implement a migration plan that will assist users in
transitioning to the stable K8s semantic conventions.

When existing K8s instrumentations published by OpenTelemetry are
updated to the stable K8s semantic conventions, they:

- SHOULD introduce an environment variable `OTEL_SEMCONV_STABILITY_OPT_IN` in
  their existing major version, which accepts:
  - `k8s` - emit the stable K8s conventions, and stop emitting
    the old K8s conventions that the instrumentation emitted previously.
  - `k8s/dup` - emit both the old and the stable K8s conventions,
    allowing for a phased rollout of the stable semantic conventions.
  - The default behavior (in the absence of one of these values) is to continue
    emitting whatever version of the old K8s conventions the
    instrumentation was emitting previously.
- Need to maintain (security patching at a minimum) their existing major version
  for at least six months after it starts emitting both sets of conventions.
- May drop the environment variable in their next major version and emit only
  the stable K8s conventions.

Specifically for the OpenTelemetry Collector:

The transition will happen through two different feature gates.
One for enabling the new schema called `semconv.k8s.enableStable`,
and one for disabling the old schema called `semconv.k8s.disableLegacy`. Then:

- On alpha the old schema is enabled by default (`semconv.k8s.disableLegacy` defaults to false),
  while the new schema is disabled by default (`semconv.k8s.enableStable` defaults to false).
- On beta/stable the old schema is disabled by default (`semconv.k8s.disableLegacy` defaults to true),
  while the new is enabled by default (`semconv.k8s.enableStable` defaults to true).
- It is an error to disable both schemas
- Both schemas can be enabled with `--feature-gates=-semconv.k8s.disableLegacy,+semconv.k8s.enableStable`.

<!-- START doctoc -->

- [Summary of changes](#summary-of-changes)
  - [K8s network metrics](#k8s-network-metrics)
  - [K8s Node allocatable metrics](#k8s-node-allocatable-metrics)
  - [K8s Deployment metrics](#k8s-deployment-metrics)
  - [K8s ReplicaSet metrics](#k8s-replicaset-metrics)
  - [K8s ReplicationController metrics](#k8s-replicationcontroller-metrics)
  - [K8s StatefulSet metrics](#k8s-statefulset-metrics)
  - [K8s HorizontalPodAutoscaler metrics](#k8s-horizontalpodautoscaler-metrics)
  - [K8s DaemonSet metrics](#k8s-daemonset-metrics)
  - [K8s Job metrics](#k8s-job-metrics)
  - [K8s Cronjob metrics](#k8s-cronjob-metrics)
  - [K8s Namespace metrics](#k8s-namespace-metrics)
  - [K8s ResourceQuota resource](#k8s-resourcequota-resource)
  - [K8s ReplicationController resource](#k8s-replicationcontroller-resource)
  - [K8s Container metrics](#k8s-container-metrics)
  - [K8s ResourceQuota metrics](#k8s-resourcequota-metrics)
  - [OpenShift ClusterResourceQuota metrics](#openshift-clusterresourcequota-metrics)
  - [K8s Node condition metrics](#k8s-node-condition-metrics)
  - [K8s Filesystem metrics](#k8s-filesystem-metrics)
  - [K8s Pod Volume metrics](#k8s-pod-volume-metrics)
  - [K8s Pod CPU metrics](#k8s-pod-cpu-metrics)
  - [K8s Pod memory limit and request metrics](#k8s-pod-memory-limit-and-request-metrics)
  - [K8s Pod Memory metrics](#k8s-pod-memory-metrics)
  - [Container memory metrics](#container-memory-metrics)
  - [K8s Node memory metrics](#k8s-node-memory-metrics)
  - [Container Runtime](#container-runtime)
  - [K8s Pod Status Phase and Reason](#k8s-pod-status-phase-and-reason)
  - [K8s labels and annotations](#k8s-labels-and-annotations)
  - [K8s Pod/Node and Container Memory Usage](#k8s-podnode-and-container-memory-usage)

<!-- END doctoc -->

## Summary of changes

This section summarizes the changes made to the K8s semantic conventions
from a range of versions. Each starting version shows all the changes required
to bring the conventions to stable.

### K8s network metrics

The K8s network metrics implemented by the Collector and specifically the
[kubeletstats](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.112.0/receiver/kubeletstatsreceiver/documentation.md)
receiver were introduced as semantic conventions
in [v1.29.0](https://github.com/open-telemetry/semantic-conventions/blob/v1.29.0/docs/system/k8s-metrics.md).

The changes in their attributes are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                      |
| ---------------------------------------------------------------------------------- | ------------------------ |
| `interface`                                                                        | `network.interface.name` |
| `direction`                                                                        | `network.io.direction`   |

<!-- prettier-ignore-end -->

### K8s Node allocatable metrics

The K8s node allocatable metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.127.0/receiver/k8sclusterreceiver/documentation.md)
receiver.

The changes between collector implementation and semantic conventions:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                                              |
| ---------------------------------------------------------------------------------- | ---------------------------------------------------------------- |
| `k8s.node.allocatable_cpu`                 (type: `gauge`)                         | `k8s.node.cpu.allocatable`               (type: `updowncounter`) |
| `k8s.node.allocatable_memory`              (type: `gauge`)                         | `k8s.node.memory.allocatable`            (type: `updowncounter`) |
| `k8s.node.allocatable_ephemeral_storage`   (type: `gauge`)                         | `k8s.node.ephemeral_storage.allocatable` (type: `updowncounter`) |
| `k8s.node.allocatable_pods`                (type: `gauge`)                         | `k8s.node.pod.allocatable`              (type: `updowncounter`)  |

<!-- prettier-ignore-end -->

### K8s Deployment metrics

The K8s Deployment metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[v1.30.0](https://github.com/open-telemetry/semantic-conventions/blob/v1.30.0/docs/system/k8s-metrics.md)

The changes in their metric names and types are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                                         |
| ---------------------------------------------------------------------------------- | ----------------------------------------------------------- |
| `k8s.deployment.desired`       (type: `gauge`)                                     | `k8s.deployment.pod.desired` (type: `updowncounter`)        |
| `k8s.deployment.available`     (type: `gauge`)                                     | `k8s.deployment.pod.available`      (type: `updowncounter`) |

<!-- prettier-ignore-end -->

### K8s ReplicaSet metrics

The K8s ReplicaSet metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[v1.30.0](https://github.com/open-telemetry/semantic-conventions/blob/v1.30.0/docs/system/k8s-metrics.md).

The changes in their metric names and types are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                                    |
| ---------------------------------------------------------------------------------- | ------------------------------------------------------ |
| `k8s.replicaset.desired`           (type: `gauge`)                                 | `k8s.replicaset.pod.desired` (type: `updowncounter`)   |
| `k8s.replicaset.available`         (type: `gauge`)                                 | `k8s.replicaset.pod.available` (type: `updowncounter`) |

<!-- prettier-ignore-end -->

### K8s ReplicationController metrics

The K8s ReplicationController metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[v1.30.0](https://github.com/open-telemetry/semantic-conventions/blob/v1.30.0/docs/system/k8s-metrics.md).

The changes in their metric names and types are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                                               |
| ---------------------------------------------------------------------------------- | ----------------------------------------------------------------- |
| `k8s.replication_controller.desired`           (type: `gauge`)                     | `k8s.replicationcontroller.pod.desired` (type: `updowncounter`)   |
| `k8s.replication_controller.available`         (type: `gauge`)                     | `k8s.replicationcontroller.pod.available` (type: `updowncounter`) |

<!-- prettier-ignore-end -->

### K8s StatefulSet metrics

The K8s StatefulSet metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[v1.30.0](https://github.com/open-telemetry/semantic-conventions/blob/v1.30.0/docs/system/k8s-metrics.md).

The changes in their metric types are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                                     |
| ---------------------------------------------------------------------------------- | ------------------------------------------------------- |
| `k8s.statefulset.desired_pods`                  (type: `gauge`)                    | `k8s.statefulset.pod.desired` (type: `updowncounter`)   |
| `k8s.statefulset.ready_pods`                  (type: `gauge`)                      | `k8s.statefulset.pod.ready` (type: `updowncounter`)     |
| `k8s.statefulset.current_pods`                       (type: `gauge`)               | `k8s.statefulset.pod.current`  (type: `updowncounter`)  |
| `k8s.statefulset.updated_pods`                      (type: `gauge`)                | `k8s.statefulset.pod.updated`   (type: `updowncounter`) |

<!-- prettier-ignore-end -->

### K8s HorizontalPodAutoscaler metrics

The K8s HorizontalPodAutoscaler metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[v1.30.0](https://github.com/open-telemetry/semantic-conventions/blob/v1.30.0/docs/system/k8s-metrics.md).

The changes in their metric names and types are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                           |
| ---------------------------------------------------------------------------------- | --------------------------------------------- |
| `k8s.hpa.desired_replicas`                  (type: `gauge`)                        | `k8s.hpa.pod.desired` (type: `updowncounter`) |
| `k8s.hpa.current_replicas`                  (type: `gauge`)                        | `k8s.hpa.pod.current` (type: `updowncounter`) |
| `k8s.hpa.max_replicas`                       (type: `gauge`)                       | `k8s.hpa.pod.max`  (type: `updowncounter`)    |
| `k8s.hpa.min_replicas`                      (type: `gauge`)                        | `k8s.hpa.pod.min`   (type: `updowncounter`)   |

<!-- prettier-ignore-end -->

### K8s DaemonSet metrics

The K8s DaemonSet metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[v1.30.0](https://github.com/open-telemetry/semantic-conventions/blob/v1.30.0/docs/system/k8s-metrics.md).

The changes in their metric types are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                                            |
| ---------------------------------------------------------------------------------- | -------------------------------------------------------------- |
| `k8s.daemonset.current_scheduled_nodes`                  (type: `gauge`)           | `k8s.daemonset.node.current_scheduled` (type: `updowncounter`) |
| `k8s.daemonset.desired_scheduled_nodes`                  (type: `gauge`)           | `k8s.daemonset.node.desired_scheduled` (type: `updowncounter`) |
| `k8s.daemonset.misscheduled_nodes`                       (type: `gauge`)           | `k8s.daemonset.node.misscheduled`  (type: `updowncounter`)     |
| `k8s.daemonset.ready_nodes`                      (type: `gauge`)                   | `k8s.daemonset.node.ready`   (type: `updowncounter`)           |

<!-- prettier-ignore-end -->

### K8s Job metrics

The K8s Job metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[v1.30.0](https://github.com/open-telemetry/semantic-conventions/blob/v1.30.0/docs/system/k8s-metrics.md).

The changes in their metric types are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                                      |
| ---------------------------------------------------------------------------------- | -------------------------------------------------------- |
| `k8s.job.active_pods`             (type: `gauge`)                                  | `k8s.job.pod.active` (type: `updowncounter`)             |
| `k8s.job.failed_pods`             (type: `gauge`)                                  | `k8s.job.pod.failed` (type: `updowncounter`)             |
| `k8s.job.desired_successful_pods` (type: `gauge`)                                  | `k8s.job.pod.desired_successful` (type: `updowncounter`) |
| `k8s.job.max_parallel_pods`       (type: `gauge`)                                  | `k8s.job.pod.max_parallel` (type: `updowncounter`)       |

<!-- prettier-ignore-end -->

### K8s Cronjob metrics

The K8s Cronjob metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[v1.30.0](https://github.com/open-telemetry/semantic-conventions/blob/v1.30.0/docs/system/k8s-metrics.md).

The changes in their metric types are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                              |
| ---------------------------------------------------------------------------------- | ------------------------------------------------ |
| `k8s.cronjob.active_jobs` (type: `gauge`)                                          | `k8s.cronjob.job.active` (type: `updowncounter`) |

<!-- prettier-ignore-end -->

### K8s Namespace metrics

The K8s Namespace metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[v1.30.0](https://github.com/open-telemetry/semantic-conventions/blob/v1.30.0/docs/system/k8s-metrics.md).

The changes in their metrics are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New |
| ---------------------------------------------------------------------------------- | --- |
| `k8s.namespace.phase`                  (type: `gauge`), 1 for active and 0 for terminating | `k8s.namespace.phase` (type: `updowncounter`), with the attribute `k8s.namespace.phase` indicating the phase |

<!-- prettier-ignore-end -->

### K8s ResourceQuota resource

The K8s ResourceQuota attributes implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[v1.31.0](https://github.com/open-telemetry/semantic-conventions/blob/v1.31.0/docs/system/k8s-metrics.md).

The changes are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New |
| ---------------------------------------------------------------------------------- | --- |
| `k8s.resource_quota.{name,uid}` | `k8s.resourcequota.{name,uid}` |

<!-- prettier-ignore-end -->

### K8s ReplicationController resource

The K8s Replication Controller attributes implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[v1.31.0](https://github.com/open-telemetry/semantic-conventions/blob/v1.31.0/docs/system/k8s-metrics.md).

The changes are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                    |
| ---------------------------------------------------------------------------------- | -------------------------------------- |
| `k8s.replication_controller.{name,uid}`                                            | `k8s.replicationcontroller.{name,uid}` |

<!-- prettier-ignore-end -->

### K8s Container metrics

The K8s Container metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in:

- [#2178](https://github.com/open-telemetry/semantic-conventions/pull/2178) (TODO: replace with SemConv version once
available)
- [#2074](https://github.com/open-telemetry/semantic-conventions/issues/2074)
- [#2197](https://github.com/open-telemetry/semantic-conventions/issues/2197)
- [#3558](https://github.com/open-telemetry/semantic-conventions/issues/3558) (CPU and memory resize: desired/current split)
- [#3559](https://github.com/open-telemetry/semantic-conventions/pull/3559) (CPU metrics)
- [#3646](https://github.com/open-telemetry/semantic-conventions/pull/3646) (Memory metrics)
- [#4133](https://github.com/open-telemetry/semantic-conventions/issues/4133) (Memory utilization metrics)

The changes in their metrics are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New (SemConv) |
| ---------------------------------------------------------------------------------- | ----------------------------------------------------------------- |
| `k8s.container.cpu_limit` (type: `gauge`) | `k8s.container.cpu.limit.desired`, `k8s.container.cpu.limit.current` (type: `updowncounter`) |
| `k8s.container.cpu_request` (type: `gauge`) | `k8s.container.cpu.request.desired`, `k8s.container.cpu.request.current` (type: `updowncounter`) |
| `k8s.container.memory_limit` (type: `gauge`) | `k8s.container.memory.limit.desired`, `k8s.container.memory.limit.current` (type: `updowncounter`) |
| `k8s.container.memory_request` (type: `gauge`) | `k8s.container.memory.request.desired`, `k8s.container.memory.request.current` (type: `updowncounter`) |
| `k8s.container.storage_limit` (type: `gauge`) | `k8s.container.storage.limit` (type: `updowncounter`) |
| `k8s.container.storage_request` (type: `gauge`) | `k8s.container.storage.request` (type: `updowncounter`) |
| `k8s.container.ephemeralstorage_limit` (type: `gauge`) | `k8s.container.ephemeral_storage.limit` (type: `updowncounter`) |
| `k8s.container.ephemeralstorage_request` (type: `gauge`) | `k8s.container.ephemeral_storage.request` (type: `updowncounter`) |
| `k8s.container.restarts` (type: `gauge`) | `k8s.container.restart.count` (type: `updowncounter`) |
| `k8s.container.ready` (type: `gauge`) | `k8s.container.ready` (type: `updowncounter`) |
| `k8s.container.cpu_limit_utilization` (type: `gauge`) | `k8s.container.cpu.limit.utilization` (type: `gauge`) |
| `k8s.container.cpu_request_utilization` (type: `gauge`) | `k8s.container.cpu.request.utilization` (type: `gauge`) |
| `k8s.container.memory_limit_utilization` (type: `gauge`) | `k8s.container.memory.limit.utilization` (type: `gauge`) |
| `k8s.container.memory_request_utilization` (type: `gauge`) | `k8s.container.memory.request.utilization` (type: `gauge`) |

<!-- prettier-ignore-end -->

**Note:** For CPU and memory limit and request, SemConv splits each into `desired` (from spec) and `current` (from container status) to support [K8s container resource resize](https://kubernetes.io/docs/tasks/configure-pod-container/resize-container-resources/).

**Note:** The old container utilization metrics come from the Collector's
[kubeletstats](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/main/receiver/kubeletstatsreceiver/documentation.md)
receiver. The old memory utilization metrics are computed from memory usage, which includes reclaimable page
cache and can make a container appear close to its limit when it is not under memory pressure (see
[opentelemetry-collector-contrib#40444](https://github.com/open-telemetry/opentelemetry-collector-contrib/issues/40444)).
The new metrics use the container memory working set (`container.memory.working_set`) as the numerator. On Linux,
the working set excludes `inactive_file` from memory usage, and the kubelet uses the working set when ranking Pods for
eviction under memory pressure (see `k8s.pod.memory.working_set`).

**Note:** The old container CPU and memory utilization metrics are computed against the container
limits/requests defined in the Pod spec. The new metrics use the current container limit/request, as reported by
[ContainerStatus](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.34/#containerstatus-v1-core).
The two can differ while a container's resources are being
[resized in place](https://kubernetes.io/docs/tasks/configure-pod-container/resize-container-resources/)
(or if a resize is deferred or infeasible).

### K8s ResourceQuota metrics

The K8s ResourceQuota metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[github.com/open-telemetry/semantic-conventions/pull/2113](https://github.com/open-telemetry/semantic-conventions/pull/2113).

These metrics were completely re-designed. The changes are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                 |
| ---------------------------------------------------------------------------------- | ----------------------------------- |
| `k8s.resource_quota.hard_limit`                                                    | `k8s.resourcequota.{resource}.hard` |
| `k8s.resource_quota.used`                                                          | `k8s.resourcequota.{resource}.used` |
| `{resource}` attribute                                                             | Split in different metrics per type |

<!-- prettier-ignore-end -->

### OpenShift ClusterResourceQuota metrics

The OpenShift ClusterResourceQuota metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[github.com/open-telemetry/semantic-conventions/pull/2779](https://github.com/open-telemetry/semantic-conventions/pull/2779).

These metrics were completely re-designed. The changes are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                      |
| ---------------------------------------------------------------------------------- | ---------------------------------------- |
| `openshift.clusterquota.hard_limit`                                                | `openshift.clusterquota.{resource}.hard` |
| `openshift.clusterquota.used`                                                      | `openshift.clusterquota.{resource}.used` |
| `{resource}` attribute                                                             | Split in different metrics per type      |

<!-- prettier-ignore-end -->

### K8s Node condition metrics

The K8s Node condition metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[#2077](https://github.com/open-telemetry/semantic-conventions/issues/2077)

The changes in their metrics are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                                                                                                                                                   |
| ---------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `k8s.node.condition_*`                                                             | `k8s.node.condition.status` metric [0,1] with attribute `k8s.node.condition.type` for the different conditions and `k8s.node.condition.status` for true/false/unknown |

<!-- prettier-ignore-end -->

### K8s Filesystem metrics

The K8s Filesystem metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[#2392](https://github.com/open-telemetry/semantic-conventions/pull/2392)

The changes in their metrics are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                              |
| ---------------------------------------------------------------------------------- | ------------------------------------------------ |
| `k8s.node.filesystem.available` gauge                                              | `k8s.node.filesystem.available`    updowncounter |
| `k8s.node.filesystem.capacity`   gauge                                             | `k8s.node.filesystem.capacity`     updowncounter |
| `k8s.node.filesystem.usage`      gauge                                             | `k8s.node.filesystem.usage`        updowncounter |
| `k8s.pod.filesystem.available`   gauge                                             | `k8s.pod.filesystem.available`     updowncounter |
| `k8s.pod.filesystem.capacity`    gauge                                             | `k8s.pod.filesystem.capacity`      updowncounter |
| `k8s.pod.filesystem.usage`      gauge                                              | `k8s.pod.filesystem.usage`         updowncounter |
| `container.filesystem.available`    gauge                                          | `container.filesystem.available`   updowncounter |
| `container.filesystem.capacity`      gauge                                         | `container.filesystem.capacity`    updowncounter |
| `container.filesystem.usage`        gauge                                          | `container.filesystem.usage`       updowncounter |

<!-- prettier-ignore-end -->

### K8s Pod Volume metrics

The K8s Pod volume metrics implemented by the Collector and specifically the
[kubeletstats](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.165.1/receiver/kubeletstatsreceiver/documentation.md)
receiver were introduced as semantic conventions in
[#2319](https://github.com/open-telemetry/semantic-conventions/pull/2319).

The changes in these metrics are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New |
| ---------------------------------------------------------------------------------- | --- |
| `k8s.volume.available` gauge | `k8s.pod.volume.available` updowncounter |
| `k8s.volume.capacity` gauge | `k8s.pod.volume.capacity` updowncounter |
| `k8s.volume.inodes` gauge (unit `1`) | `k8s.pod.volume.inode.count` updowncounter (unit `{inode}`) |
| `k8s.volume.inodes.free` gauge (unit `1`) | `k8s.pod.volume.inode.free` updowncounter (unit `{inode}`) |
| `k8s.volume.inodes.used` gauge (unit `1`) | `k8s.pod.volume.inode.used` updowncounter (unit `{inode}`) |

<!-- prettier-ignore-end -->

The Collector records the volume attributes as resource attributes, so each
volume is reported as a separate resource. In the semantic conventions, the
metrics are associated with the `k8s.pod` entity and the volume attributes are
recorded as metric attributes. The changes in these attributes are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New |
| ---------------------------------------------------------------------------------- | --- |
| `k8s.volume.name` (resource attribute) | `k8s.pod.volume.name` (metric attribute) |
| `k8s.volume.type` (resource attribute) | `k8s.pod.volume.type` (metric attribute) |
| `k8s.persistentvolumeclaim.name` (resource attribute) | `k8s.persistentvolumeclaim.name` (metric attribute) |

<!-- prettier-ignore-end -->

For volumes backed by a PersistentVolumeClaim, when the receiver has Kubernetes
API access (`k8s_api_config`), the Collector replaces the value of
`k8s.volume.type` with the source of the bound PersistentVolume if that source
is `local`, `awsElasticBlockStore`, `gcePersistentDisk` or `glusterfs`. For
other sources, such as `csi`, the value stays `persistentVolumeClaim`.
`k8s.pod.volume.type` always records the volume source declared in the Pod spec,
which is `persistentVolumeClaim` for these volumes. The source of the
PersistentVolume is recorded in the opt-in `k8s.persistentvolume.type` attribute
instead. The `local` value of `k8s.pod.volume.type` is deprecated for this reason.

The Collector only records `k8s.volume.type` and `k8s.persistentvolumeclaim.name`
when `k8s.volume.type` is listed in the receiver's `extra_metadata_labels`
setting. The semantic conventions make `k8s.pod.volume.type` recommended and
`k8s.persistentvolumeclaim.name` conditionally required.

The opt-in `k8s.persistentvolume.name` attribute is new and has no Collector
equivalent.

### K8s Pod CPU metrics

The K8s Pod CPU utilization metrics implemented by the Collector and specifically the
[kubeletstats](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/main/receiver/kubeletstatsreceiver/documentation.md)
receiver were introduced as semantic conventions in:

- [#4064](https://github.com/open-telemetry/semantic-conventions/issues/4064) (Pod level CPU limit and request metrics)
- [opentelemetry-collector-contrib#42485](https://github.com/open-telemetry/opentelemetry-collector-contrib/issues/42485)

The changes in their metrics are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New (SemConv) |
| ---------------------------------------------------------------------------------- | ----------------------------------------------------------------- |
| `k8s.pod.cpu_limit_utilization` (type: `gauge`) | `k8s.pod.cpu.limit.utilization` (type: `gauge`) |
| `k8s.pod.cpu_request_utilization` (type: `gauge`) | `k8s.pod.cpu.request.utilization` (type: `gauge`) |

<!-- prettier-ignore-end -->

**Note:** The old metrics are computed against the sum of the Pod's container limits/requests and are
not emitted if any container is missing one. The new metrics use the Pod level value, as reported by
[PodStatus](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.35/#podstatus-v1-core).
The new metrics can appear for Pods that had no old metric, for example Pods with Pod level resources or
Pods where only some containers set a request. They can also be missing where the old metric was emitted:
`PodStatus.resources` was added in K8s 1.35 and is only populated by default from K8s 1.36, so the new
metrics are not emitted on K8s 1.34 and earlier (or on K8s 1.35 unless both
`InPlacePodLevelResourcesVerticalScaling` and `NodeDeclaredFeatures` are enabled).

**Note:** SemConv additionally defines `k8s.pod.cpu.limit.desired`, `k8s.pod.cpu.limit.current`,
`k8s.pod.cpu.request.desired` and `k8s.pod.cpu.request.current`, which have no equivalent in the old Collector metrics.
As for containers, limit and request are split into `desired` (from `spec.resources`) and `current` (from
`status.resources`) to support
[Pod level resources](https://kubernetes.io/docs/tasks/configure-pod-container/assign-pod-level-resources/)
and [Pod level resource resize](https://kubernetes.io/docs/tasks/configure-pod-container/resize-container-resources/).

### K8s Pod memory limit and request metrics

The K8s Pod memory utilization metrics implemented by the Collector and specifically the
[kubeletstats](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/main/receiver/kubeletstatsreceiver/documentation.md)
receiver were introduced as semantic conventions in:

- [#4133](https://github.com/open-telemetry/semantic-conventions/issues/4133) (Pod level memory limit and request metrics)

The changes in their metrics are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New (SemConv) |
| ---------------------------------------------------------------------------------- | ----------------------------------------------------------------- |
| `k8s.pod.memory_limit_utilization` (type: `gauge`) | `k8s.pod.memory.limit.utilization` (type: `gauge`) |
| `k8s.pod.memory_request_utilization` (type: `gauge`) | `k8s.pod.memory.request.utilization` (type: `gauge`) |

<!-- prettier-ignore-end -->

**Note:** The old metrics are computed from the Pod's memory usage against the sum of the Pod's
container limits/requests, and are not emitted if any container is missing one. The new metrics use the Pod
memory working set (`k8s.pod.memory.working_set`) as the numerator, since the working set excludes
`inactive_file` from memory usage and is used by the kubelet when ranking Pods for eviction under memory pressure (see
[opentelemetry-collector-contrib#40444](https://github.com/open-telemetry/opentelemetry-collector-contrib/issues/40444)).
The new metrics use the Pod level value as the denominator, as reported by
[PodStatus](https://kubernetes.io/docs/reference/generated/kubernetes-api/v1.35/#podstatus-v1-core).
The new metrics can appear for Pods that had no old metric, for example Pods with Pod level resources or
Pods where only some containers set a request. They can also be missing where the old metric was emitted:
`PodStatus.resources` was added in K8s 1.35 and is only populated by default from K8s 1.36, so the new
metrics are not emitted on K8s 1.34 and earlier (or on K8s 1.35 unless both
`InPlacePodLevelResourcesVerticalScaling` and `NodeDeclaredFeatures` are enabled).

**Note:** SemConv additionally defines `k8s.pod.memory.limit.desired`, `k8s.pod.memory.limit.current`,
`k8s.pod.memory.request.desired` and `k8s.pod.memory.request.current`, which have no equivalent in the old Collector metrics.
As for containers, limit and request are split into `desired` (from `spec.resources`) and `current` (from
`status.resources`) to support
[Pod level resources](https://kubernetes.io/docs/tasks/configure-pod-container/assign-pod-level-resources/)
and [Pod level resource resize](https://kubernetes.io/docs/tasks/configure-pod-container/resize-container-resources/).

### K8s Pod Memory metrics

The K8s Pod memory metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.119.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[#1490](https://github.com/open-telemetry/semantic-conventions/issues/1490).

The changes in these metrics are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                                                              |
| ---------------------------------------------------------------------------------- | -------------------------------------------------------------------------------- |
| `k8s.pod.memory.page_faults`                                                       | `k8s.pod.paging.faults` with attribute `system.paging.fault.type` set to `minor` |
| `k8s.pod.memory.major_page_faults`                                                 | `k8s.pod.paging.faults` with attribute `system.paging.fault.type` set to `major` |

<!-- prettier-ignore-end -->

### Container memory metrics

The Container memory metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.119.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[#1490](https://github.com/open-telemetry/semantic-conventions/issues/1490).

The changes in these metrics are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                                                                |
| ---------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| `container.memory.page_faults`                                                     | `container.paging.faults` with attribute `system.paging.fault.type` set to `minor` |
| `container.memory.major_page_faults`                                               | `container.paging.faults` with attribute `system.paging.fault.type` set to `major` |

<!-- prettier-ignore-end -->

### K8s Node memory metrics

The K8s Node memory metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.119.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[#1490](https://github.com/open-telemetry/semantic-conventions/issues/1490).

The changes in these metrics are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                                                               |
| ---------------------------------------------------------------------------------- | --------------------------------------------------------------------------------- |
| `k8s.node.memory.page_faults`                                                      | `k8s.node.paging.faults` with attribute `system.paging.fault.type` set to `minor` |
| `k8s.node.memory.major_page_faults`                                                | `k8s.node.paging.faults` with attribute `system.paging.fault.type` set to `major` |

<!-- prettier-ignore-end -->

### Container Runtime

The container runtime has become more descriptive with changes introduced to semantic conventions
within v1.Y.Z <!--[v1.29.0](https://github.com/open-telemetry/semantic-conventions/blob/v1.29.0/docs/system/k8s-metrics.md)-->.

The changes in their attributes are the following:

<!-- prettier-ignore-start -->

| Old Attribute ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New Attribute |
| -------------------------------------------------------------------------------- | ------------- |
| `container.runtime` | `container.runtime.name` |

<!-- prettier-ignore-end -->

### K8s Pod Status Phase and Reason

The K8s Pod Status Phase and Reason metrics implemented by the Collector and specifically the
[k8scluster](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.115.0/receiver/k8sclusterreceiver/documentation.md)
receiver were introduced as semantic conventions in
[#2075](https://github.com/open-telemetry/semantic-conventions/issues/2075)

The changes in their metrics are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                                                                                   |
| ---------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------- |
| `k8s.pod.status_reason`    metric [1,6]                                            | `k8s.pod.status.reason` metric [0,1] with attribute `k8s.pod.status.reason` for the different reasons |
| `k8s.pod.phase`       metric [1, 5]                                                | `k8s.pod.status.phase` metric [0,1] with attribute `k8s.pod.phase` for the different phases           |

<!-- prettier-ignore-end -->

### K8s labels and annotations

The K8s label and annotation attributes implemented by the Collector and specifically the
[k8sattributes](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/main/processor/k8sattributesprocessor/README.md)
processor were introduced as semantic conventions in
[#625](https://github.com/open-telemetry/semantic-conventions/pull/625) (Pod),
[#2130](https://github.com/open-telemetry/semantic-conventions/pull/2130) (Node) and
[#2166](https://github.com/open-telemetry/semantic-conventions/pull/2166) (Namespace).

Unlike the receivers described above, the k8sattributes processor gates this transition behind
its own feature gates, `processor.k8sattributes.EmitV1K8sConventions` and
`processor.k8sattributes.DontEmitV0K8sConventions`, rather than the
`OTEL_SEMCONV_STABILITY_OPT_IN` environment variable. See the processor's
[Semantic Conventions Compatibility](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/main/processor/k8sattributesprocessor/README.md#semantic-conventions-compatibility)
documentation for details.

The changes in these attributes are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                              |
| ---------------------------------------------------------------------------------- | -------------------------------- |
| `k8s.pod.labels.<key>`                                                             | `k8s.pod.label.<key>`            |
| `k8s.pod.annotations.<key>`                                                        | `k8s.pod.annotation.<key>`       |
| `k8s.node.labels.<key>`                                                            | `k8s.node.label.<key>`           |
| `k8s.node.annotations.<key>`                                                       | `k8s.node.annotation.<key>`      |
| `k8s.namespace.labels.<key>`                                                       | `k8s.namespace.label.<key>`      |
| `k8s.namespace.annotations.<key>`                                                  | `k8s.namespace.annotation.<key>` |

<!-- prettier-ignore-end -->

### K8s Pod/Node and Container Memory Usage

The memory usage metrics implemented by the Collector and specifically the
[kubeletstats](https://github.com/open-telemetry/opentelemetry-collector-contrib/blob/v0.150.0/receiver/kubeletstatsreceiver/documentation.md)
receiver changed their instrument types in
[#3889](https://github.com/open-telemetry/semantic-conventions/pull/3889) in alignment with the rest
of the project.

The changes are the following:

<!-- prettier-ignore-start -->

| Old (Collector) ![changed](https://img.shields.io/badge/changed-orange?style=flat) | New                                      |
| ---------------------------------------------------------------------------------- | ---------------------------------------- |
| `k8s.pod.memory.usage`   gauge                                                     | `k8s.pod.memory.usage`   updowncounter   |
| `k8s.node.memory.usage`  gauge                                                     | `k8s.node.memory.usage`  updowncounter   |
| `container.memory.usage` counter                                                   | `container.memory.usage` updowncounter   |

<!-- prettier-ignore-end -->
