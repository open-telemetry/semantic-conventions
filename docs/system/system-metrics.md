<!--- Hugo front matter used to generate the website version of this page:
linkTitle: System
--->

# Semantic conventions for system metrics

**Status**: [Development][DocumentStatus]

This document describes instruments and attributes for common system level
metrics in OpenTelemetry. Consider the [general metric semantic
conventions](/docs/general/metrics.md#general-guidelines) when creating
instruments not explicitly defined in the specification.

The `system.*` namespace SHOULD be exclusively used to report hosts' metrics.
The `system.*` namespace SHOULD only be used when the metrics are collected from within the target system. (physical servers, virtual machines etc).
Metrics collected from technology-specific, well-defined APIs (e.g. Kubelet's API or container runtimes)
should be reported under their respective namespace (e.g. `k8s.*`, `container.*`).
Resource attributes related to a host, SHOULD be reported under the `host.*` namespace.

<!-- START doctoc -->

- [General metrics](#general-metrics)
  - [Metric: `system.uptime`](#metric-systemuptime)
- [Processor metrics](#processor-metrics)
  - [Metric: `system.cpu.physical.count`](#metric-systemcpuphysicalcount)
  - [Metric: `system.cpu.logical.count`](#metric-systemcpulogicalcount)
  - [Metric: `system.cpu.time`](#metric-systemcputime)
  - [Metric: `system.cpu.frequency`](#metric-systemcpufrequency)
  - [Metric: `system.cpu.utilization`](#metric-systemcpuutilization)
- [Memory metrics](#memory-metrics)
  - [Metric: `system.memory.usage`](#metric-systemmemoryusage)
  - [Metric: `system.memory.limit`](#metric-systemmemorylimit)
  - [Metric: `system.memory.utilization`](#metric-systemmemoryutilization)
- [Paging/Swap Metrics](#pagingswap-metrics)
  - [Metric: `system.paging.usage`](#metric-systempagingusage)
  - [Metric: `system.paging.utilization`](#metric-systempagingutilization)
  - [Metric: `system.paging.faults`](#metric-systempagingfaults)
  - [Metric: `system.paging.operations`](#metric-systempagingoperations)
- [Disk controller metrics](#disk-controller-metrics)
  - [Metric: `system.disk.io`](#metric-systemdiskio)
  - [Metric: `system.disk.operations`](#metric-systemdiskoperations)
  - [Metric: `system.disk.io_time`](#metric-systemdiskio_time)
  - [Metric: `system.disk.operation_time`](#metric-systemdiskoperation_time)
  - [Metric: `system.disk.merged`](#metric-systemdiskmerged)
  - [Metric: `system.disk.limit`](#metric-systemdisklimit)
- [Filesystem metrics](#filesystem-metrics)
  - [Metric: `system.filesystem.usage`](#metric-systemfilesystemusage)
  - [Metric: `system.filesystem.utilization`](#metric-systemfilesystemutilization)
  - [Metric: `system.filesystem.limit`](#metric-systemfilesystemlimit)
  - [Metric: `system.filesystem.lock.count`](#metric-systemfilesystemlockcount)
- [Network metrics](#network-metrics)
  - [Metric: `system.network.packet.dropped`](#metric-systemnetworkpacketdropped)
  - [Metric: `system.network.packet.count`](#metric-systemnetworkpacketcount)
  - [Metric: `system.network.errors`](#metric-systemnetworkerrors)
  - [Metric: `system.network.io`](#metric-systemnetworkio)
  - [Metric: `system.network.connection.count`](#metric-systemnetworkconnectioncount)
- [Aggregate system process metrics](#aggregate-system-process-metrics)
  - [Metric: `system.process.count`](#metric-systemprocesscount)
  - [Metric: `system.process.created`](#metric-systemprocesscreated)
  - [Metric: `system.process.limit`](#metric-systemprocesslimit)
- [`system.memory.{os}.` - OS Specific System Memory Metrics](#systemmemoryos---os-specific-system-memory-metrics)
  - [Metric: `system.memory.linux.available`](#metric-systemmemorylinuxavailable)
  - [Metric: `system.memory.linux.buffers`](#metric-systemmemorylinuxbuffers)
  - [Metric: `system.memory.linux.cached`](#metric-systemmemorylinuxcached)
  - [Metric: `system.memory.linux.free`](#metric-systemmemorylinuxfree)
  - [Metric: `system.memory.linux.hugepages.limit`](#metric-systemmemorylinuxhugepageslimit)
  - [Metric: `system.memory.linux.hugepages.page_size`](#metric-systemmemorylinuxhugepagespage_size)
  - [Metric: `system.memory.linux.hugepages.reserved`](#metric-systemmemorylinuxhugepagesreserved)
  - [Metric: `system.memory.linux.hugepages.surplus`](#metric-systemmemorylinuxhugepagessurplus)
  - [Metric: `system.memory.linux.hugepages.usage`](#metric-systemmemorylinuxhugepagesusage)
  - [Metric: `system.memory.linux.hugepages.utilization`](#metric-systemmemorylinuxhugepagesutilization)
  - [Metric: `system.memory.linux.shared`](#metric-systemmemorylinuxshared)
  - [Metric: `system.memory.linux.slab.usage`](#metric-systemmemorylinuxslabusage)
- [Linux Pressure Stall Information (PSI) metrics](#linux-pressure-stall-information-psi-metrics)
  - [Metric: `system.cpu.linux.pressure.some_time`](#metric-systemcpulinuxpressuresome_time)
  - [Metric: `system.io.linux.pressure.full_time`](#metric-systemiolinuxpressurefull_time)
  - [Metric: `system.io.linux.pressure.some_time`](#metric-systemiolinuxpressuresome_time)
  - [Metric: `system.irq.linux.pressure.full_time`](#metric-systemirqlinuxpressurefull_time)
  - [Metric: `system.memory.linux.pressure.full_time`](#metric-systemmemorylinuxpressurefull_time)
  - [Metric: `system.memory.linux.pressure.some_time`](#metric-systemmemorylinuxpressuresome_time)

<!-- END doctoc -->

> [!IMPORTANT]
> Existing instrumentations and collector that are using
> [v1.21.0 of this document](https://github.com/open-telemetry/semantic-conventions/blob/v1.21.0/docs/system/system-metrics.md)
> (or prior):
>
> * SHOULD NOT adopt any breaking changes from document until the system
>   semantic conventions are marked stable. Conventions include, but are not
>   limited to, attributes, metric names, and unit of measure.
> * SHOULD introduce a control mechanism to allow users to opt-in to the new
>   conventions once the migration plan is finalized.

## General metrics

### Metric: `system.uptime`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.uptime -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.uptime` | Gauge | `s` | The time the system has been running. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Instrumentations SHOULD use a gauge with type `double` and measure uptime in seconds as a floating point number with the highest precision available.
The actual accuracy would depend on the instrumentation and operating system.

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

## Processor metrics

**Description:** System level processor metrics captured under the namespace `system.cpu`.

### Metric: `system.cpu.physical.count`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.cpu.physical.count -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.cpu.physical.count` | UpDownCounter | `{cpu}` | Reports the number of actual physical processor cores on the hardware. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Calculated by multiplying the number of sockets by the number of cores per socket

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.cpu.logical.count`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.cpu.logical.count -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.cpu.logical.count` | UpDownCounter | `{cpu}` | Reports the number of logical (virtual) processor cores created by the operating system to manage multitasking. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Calculated by multiplying the number of sockets by the number of cores per socket, and then by the number of threads per core

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.cpu.time`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.cpu.time -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.cpu.time` | Counter | `s` | Seconds each logical CPU spent on each mode. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`cpu.mode`](/docs/registry/cpu/README.md#cpu.mode) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The mode of the CPU [1] | `user`; `system` [(see more)](#cpu-mode-values) |
| [`cpu.logical_number`](/docs/registry/cpu/README.md#cpu.logical_number) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Opt-In` | int | The identifier of a logical execution target (CPU) as seen by the operating system, in the range [0..n-1]. [2] | `1` |

**[1] `cpu.mode`:** Following states SHOULD be used: `user`, `system`, `nice`, `idle`, `iowait`, `interrupt`, `steal`

**[2] `cpu.logical_number`:** On systems with simultaneous multithreading (SMT) enabled — such as Intel Hyper-Threading or AMD SMT — this value will usually differ from the physical core number, because each core presents multiple logical CPUs for the system to use.

---

<a id="cpu-mode-values"></a>

`cpu.mode` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `idle` | Idle | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `interrupt` | Interrupt | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `iowait` | IO Wait | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `nice` | Nice | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `steal` | Steal | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `system` | System | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `user` | User | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.cpu.frequency`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.cpu.frequency -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.cpu.frequency` | Gauge | `Hz` | Operating frequency of the logical CPU in Hertz. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`cpu.logical_number`](/docs/registry/cpu/README.md#cpu.logical_number) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | int | The identifier of a logical execution target (CPU) as seen by the operating system, in the range [0..n-1]. [1] | `1` |

**[1] `cpu.logical_number`:** On systems with simultaneous multithreading (SMT) enabled — such as Intel Hyper-Threading or AMD SMT — this value will usually differ from the physical core number, because each core presents multiple logical CPUs for the system to use.

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.cpu.utilization`

<!-- semconv metric.system.cpu.utilization -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

This metric is [opt-in](/docs/general/signal-requirement-level.md#opt-in).

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.cpu.utilization` | Gauge | `1` | For each logical CPU, the utilization is calculated as the change in cumulative CPU time (cpu.time) over a measurement interval, divided by the elapsed time. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`cpu.mode`](/docs/registry/cpu/README.md#cpu.mode) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The mode of the CPU [1] | `user`; `system` [(see more)](#cpu-mode-values) |
| [`cpu.logical_number`](/docs/registry/cpu/README.md#cpu.logical_number) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Opt-In` | int | The identifier of a logical execution target (CPU) as seen by the operating system, in the range [0..n-1]. [2] | `1` |

**[1] `cpu.mode`:** Following modes SHOULD be used: `user`, `system`, `nice`, `idle`, `iowait`, `interrupt`, `steal`

**[2] `cpu.logical_number`:** On systems with simultaneous multithreading (SMT) enabled — such as Intel Hyper-Threading or AMD SMT — this value will usually differ from the physical core number, because each core presents multiple logical CPUs for the system to use.

---

<a id="cpu-mode-values"></a>

`cpu.mode` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `idle` | Idle | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `interrupt` | Interrupt | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `iowait` | IO Wait | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `nice` | Nice | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `steal` | Steal | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `system` | System | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `user` | User | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

## Memory metrics

**Description:** System level memory metrics capture under the namespace `system.memory`.
This does not include [paging/swap memory](#pagingswap-metrics).

### Metric: `system.memory.usage`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.memory.usage -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.usage` | UpDownCounter | `By` | Reports memory by state. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** The sum of the `used` and `available` state values SHOULD be equal to `system.memory.limit`.

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`system.memory.state`](/docs/registry/system/README.md#system.memory.state) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The memory state | `used`; `available` [(see more)](#system-memory-state-values) |

---

<a id="system-memory-state-values"></a>

`system.memory.state` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `available` | An estimate of how much memory is available for starting new applications, without causing swapping. [1] | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `used` | Actual used virtual memory in bytes. [2] | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

**[1]:** Calculation based on the operating system metrics. On Linux, this corresponds to "MemAvailable" from /proc/meminfo.

**[2]:** Calculation based on the operating system metrics. On Linux, this corresponds to "MemTotal - MemAvailable" from /proc/meminfo, which more accurately reflects memory in active use by applications compared to older formulas based on free, cached, and buffers. If MemAvailable is not available, a fallback to those older formulas may be used.

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.memory.limit`

<!-- semconv metric.system.memory.limit -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

This metric is [opt-in](/docs/general/signal-requirement-level.md#opt-in).

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.limit` | UpDownCounter | `By` | Total virtual memory available in the system. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.memory.utilization`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.memory.utilization -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.utilization` | Gauge | `1` | Fraction of memory bytes by state. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** The sum of the `used` and `available` state values SHOULD be equal to 1.

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`system.memory.state`](/docs/registry/system/README.md#system.memory.state) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The memory state | `used`; `available` [(see more)](#system-memory-state-values) |

---

<a id="system-memory-state-values"></a>

`system.memory.state` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `available` | An estimate of how much memory is available for starting new applications, without causing swapping. [1] | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `used` | Actual used virtual memory in bytes. [2] | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

**[1]:** Calculation based on the operating system metrics. On Linux, this corresponds to "MemAvailable" from /proc/meminfo.

**[2]:** Calculation based on the operating system metrics. On Linux, this corresponds to "MemTotal - MemAvailable" from /proc/meminfo, which more accurately reflects memory in active use by applications compared to older formulas based on free, cached, and buffers. If MemAvailable is not available, a fallback to those older formulas may be used.

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

## Paging/Swap Metrics

**Description:** System level paging/swap memory metrics captured under the namespace `system.paging`.

### Metric: `system.paging.usage`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.paging.usage -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.paging.usage` | UpDownCounter | `By` | UNIX swap or windows pagefile usage. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`system.device.name`](/docs/registry/system/README.md#system.device.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | Unique identifier for the device responsible for managing paging operations. | `/dev/dm-0` |
| [`system.paging.state`](/docs/registry/system/README.md#system.paging.state) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The memory paging state | `free` [(see more)](#system-paging-state-values) |

---

<a id="system-paging-state-values"></a>

`system.paging.state` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `free` | free | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `used` | used | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.paging.utilization`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.paging.utilization -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.paging.utilization` | Gauge | `1` | Swap (UNIX) or pagefile (windows) utilization. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`system.device.name`](/docs/registry/system/README.md#system.device.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | Unique identifier for the device responsible for managing paging operations. | `/dev/dm-0` |
| [`system.paging.state`](/docs/registry/system/README.md#system.paging.state) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The memory paging state | `free` [(see more)](#system-paging-state-values) |

---

<a id="system-paging-state-values"></a>

`system.paging.state` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `free` | free | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `used` | used | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.paging.faults`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.paging.faults -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.paging.faults` | Counter | `{fault}` | The number of page faults. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`system.paging.fault.type`](/docs/registry/system/README.md#system.paging.fault.type) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The paging fault type | `minor` [(see more)](#system-paging-fault-type-values) |

---

<a id="system-paging-fault-type-values"></a>

`system.paging.fault.type` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `major` | major | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `minor` | minor | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.paging.operations`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.paging.operations -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.paging.operations` | Counter | `{operation}` | The number of paging operations. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`system.paging.direction`](/docs/registry/system/README.md#system.paging.direction) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The paging access direction | `in` [(see more)](#system-paging-direction-values) |
| [`system.paging.fault.type`](/docs/registry/system/README.md#system.paging.fault.type) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The paging fault type | `minor` [(see more)](#system-paging-fault-type-values) |

---

<a id="system-paging-direction-values"></a>

`system.paging.direction` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `in` | in | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `out` | out | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

---

<a id="system-paging-fault-type-values"></a>

`system.paging.fault.type` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `major` | major | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `minor` | minor | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

## Disk controller metrics

**Description:** System level disk performance metrics captured under the namespace `system.disk`.

### Metric: `system.disk.io`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.disk.io -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.disk.io` | Counter | `By` | Disk bytes transferred. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`disk.io.direction`](/docs/registry/disk/README.md#disk.io.direction) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The disk IO operation direction. | `read` [(see more)](#disk-io-direction-values) |
| [`system.device.name`](/docs/registry/system/README.md#system.device.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The OS level identifier for a device, such as disk, partition or network interface. | `/dev/sda`; `eth0`; `\network-drive` |

---

<a id="disk-io-direction-values"></a>

`disk.io.direction` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `read` | read | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `write` | write | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.disk.operations`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.disk.operations -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.disk.operations` | Counter | `{operation}` | Disk operations count. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`disk.io.direction`](/docs/registry/disk/README.md#disk.io.direction) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The disk IO operation direction. | `read` [(see more)](#disk-io-direction-values) |
| [`system.device.name`](/docs/registry/system/README.md#system.device.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The OS level identifier for a device, such as disk, partition or network interface. | `/dev/sda`; `eth0`; `\network-drive` |

---

<a id="disk-io-direction-values"></a>

`disk.io.direction` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `read` | read | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `write` | write | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.disk.io_time`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.disk.io_time -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.disk.io_time` | Counter | `s` | Time disk spent activated. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** The real elapsed time ("wall clock") used in the I/O path (time from operations running in parallel are not counted). Measured as:

- Linux: Field 13 from [procfs-diskstats](https://www.kernel.org/doc/Documentation/ABI/testing/procfs-diskstats)
- Windows: The complement of
  ["Disk\% Idle Time"](https://learn.microsoft.com/archive/blogs/askcore/windows-performance-monitor-disk-counters-explained#windows-performance-monitor-disk-counters-explained)
  performance counter: `uptime * (100 - "Disk\% Idle Time") / 100`

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`system.device.name`](/docs/registry/system/README.md#system.device.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The OS level identifier for a device, such as disk, partition or network interface. | `/dev/sda`; `eth0`; `\network-drive` |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.disk.operation_time`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.disk.operation_time -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.disk.operation_time` | Counter | `s` | Sum of the time each operation took to complete. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Because it is the sum of time each request took, parallel-issued requests each contribute to make the count grow. Measured as:

- Linux: Fields 7 & 11 from [procfs-diskstats](https://www.kernel.org/doc/Documentation/ABI/testing/procfs-diskstats)
- Windows: "Avg. Disk sec/Read" perf counter multiplied by "Disk Reads/sec" perf counter (similar for Writes)

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`disk.io.direction`](/docs/registry/disk/README.md#disk.io.direction) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The disk IO operation direction. | `read` [(see more)](#disk-io-direction-values) |
| [`system.device.name`](/docs/registry/system/README.md#system.device.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The OS level identifier for a device, such as disk, partition or network interface. | `/dev/sda`; `eth0`; `\network-drive` |

---

<a id="disk-io-direction-values"></a>

`disk.io.direction` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `read` | read | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `write` | write | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.disk.merged`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.disk.merged -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.disk.merged` | Counter | `{operation}` | The number of disk reads/writes merged into single physical disk access operations. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`disk.io.direction`](/docs/registry/disk/README.md#disk.io.direction) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The disk IO operation direction. | `read` [(see more)](#disk-io-direction-values) |
| [`system.device.name`](/docs/registry/system/README.md#system.device.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The OS level identifier for a device, such as disk, partition or network interface. | `/dev/sda`; `eth0`; `\network-drive` |

---

<a id="disk-io-direction-values"></a>

`disk.io.direction` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `read` | read | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `write` | write | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.disk.limit`

<!-- semconv metric.system.disk.limit -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

This metric is [opt-in](/docs/general/signal-requirement-level.md#opt-in).

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.disk.limit` | UpDownCounter | `By` | The total storage capacity of the disk. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`system.device.name`](/docs/registry/system/README.md#system.device.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The OS level identifier for a device, such as disk, partition or network interface. | `/dev/sda`; `eth0`; `\network-drive` |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

## Filesystem metrics

**Description:** System level filesystem metrics captured under the namespace `system.filesystem`.

### Metric: `system.filesystem.usage`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.filesystem.usage -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.filesystem.usage` | UpDownCounter | `By` | Reports a filesystem's space usage across different states. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** The sum of all `system.filesystem.usage` values over the different `system.filesystem.state` attributes
SHOULD equal the total storage capacity of the filesystem, that is `system.filesystem.limit`.

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`system.device.name`](/docs/registry/system/README.md#system.device.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | Identifier for the device where the filesystem resides. | `/dev/sda`; `\network-drive` |
| [`system.filesystem.mode`](/docs/registry/system/README.md#system.filesystem.mode) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The access mode of the mounted filesystem. [1] | `rw`; `ro` |
| [`system.filesystem.mountpoint`](/docs/registry/system/README.md#system.filesystem.mountpoint) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The path where the filesystem is mounted. [2] | `/mnt/data`; `C:`; `C:\Data` |
| [`system.filesystem.state`](/docs/registry/system/README.md#system.filesystem.state) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The filesystem space allocation state. | `used`; `free` [(see more)](#system-filesystem-state-values) |
| [`system.filesystem.type`](/docs/registry/system/README.md#system.filesystem.type) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The filesystem type. [3] | `ext4`; `ntfs` [(see more)](#system-filesystem-type-values) |

**[1] `system.filesystem.mode`:** Typically `rw`, `ro`, or `unknown` when the access mode cannot be determined. On Windows, read-only volumes are reported as `ro` and writable volumes as `rw`.

**[2] `system.filesystem.mountpoint`:** A directory path on POSIX systems, or a drive letter or mounted folder on Windows.

**[3] `system.filesystem.type`:** Filesystems without a well-known value use the type name reported by the OS (for example, `xfs`, `apfs`, `tmpfs`, or `nfs`).

---

<a id="system-filesystem-state-values"></a>

`system.filesystem.state` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `free` | Unallocated space available to regular users. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `reserved` | Unallocated space reserved for privileged users or system use. [4] | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `used` | Space currently allocated to files and filesystem metadata. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

**[4]:** On POSIX systems, this corresponds to free blocks available only to privileged users. Not reported on Windows.

---

<a id="system-filesystem-type-values"></a>

`system.filesystem.type` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `exfat` | exfat | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `ext4` | ext4 | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `fat32` | fat32 | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `hfsplus` | hfsplus | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `ntfs` | ntfs | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `refs` | refs | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.filesystem.utilization`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.filesystem.utilization -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.filesystem.utilization` | Gauge | `1` | Fraction of filesystem bytes used. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`system.device.name`](/docs/registry/system/README.md#system.device.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | Identifier for the device where the filesystem resides. | `/dev/sda`; `\network-drive` |
| [`system.filesystem.mode`](/docs/registry/system/README.md#system.filesystem.mode) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The access mode of the mounted filesystem. [1] | `rw`; `ro` |
| [`system.filesystem.mountpoint`](/docs/registry/system/README.md#system.filesystem.mountpoint) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The path where the filesystem is mounted. [2] | `/mnt/data`; `C:`; `C:\Data` |
| [`system.filesystem.state`](/docs/registry/system/README.md#system.filesystem.state) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The filesystem space allocation state. | `used`; `free` [(see more)](#system-filesystem-state-values) |
| [`system.filesystem.type`](/docs/registry/system/README.md#system.filesystem.type) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The filesystem type. [3] | `ext4`; `ntfs` [(see more)](#system-filesystem-type-values) |

**[1] `system.filesystem.mode`:** Typically `rw`, `ro`, or `unknown` when the access mode cannot be determined. On Windows, read-only volumes are reported as `ro` and writable volumes as `rw`.

**[2] `system.filesystem.mountpoint`:** A directory path on POSIX systems, or a drive letter or mounted folder on Windows.

**[3] `system.filesystem.type`:** Filesystems without a well-known value use the type name reported by the OS (for example, `xfs`, `apfs`, `tmpfs`, or `nfs`).

---

<a id="system-filesystem-state-values"></a>

`system.filesystem.state` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `free` | Unallocated space available to regular users. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `reserved` | Unallocated space reserved for privileged users or system use. [4] | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `used` | Space currently allocated to files and filesystem metadata. | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

**[4]:** On POSIX systems, this corresponds to free blocks available only to privileged users. Not reported on Windows.

---

<a id="system-filesystem-type-values"></a>

`system.filesystem.type` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `exfat` | exfat | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `ext4` | ext4 | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `fat32` | fat32 | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `hfsplus` | hfsplus | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `ntfs` | ntfs | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `refs` | refs | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.filesystem.limit`

<!-- semconv metric.system.filesystem.limit -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

This metric is [opt-in](/docs/general/signal-requirement-level.md#opt-in).

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.filesystem.limit` | UpDownCounter | `By` | The total storage capacity of the filesystem. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`system.device.name`](/docs/registry/system/README.md#system.device.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | Identifier for the device where the filesystem resides. | `/dev/sda`; `\network-drive` |
| [`system.filesystem.mode`](/docs/registry/system/README.md#system.filesystem.mode) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The access mode of the mounted filesystem. [1] | `rw`; `ro` |
| [`system.filesystem.mountpoint`](/docs/registry/system/README.md#system.filesystem.mountpoint) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The path where the filesystem is mounted. [2] | `/mnt/data`; `C:`; `C:\Data` |
| [`system.filesystem.type`](/docs/registry/system/README.md#system.filesystem.type) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The filesystem type. [3] | `ext4`; `ntfs` [(see more)](#system-filesystem-type-values) |

**[1] `system.filesystem.mode`:** Typically `rw`, `ro`, or `unknown` when the access mode cannot be determined. On Windows, read-only volumes are reported as `ro` and writable volumes as `rw`.

**[2] `system.filesystem.mountpoint`:** A directory path on POSIX systems, or a drive letter or mounted folder on Windows.

**[3] `system.filesystem.type`:** Filesystems without a well-known value use the type name reported by the OS (for example, `xfs`, `apfs`, `tmpfs`, or `nfs`).

---

<a id="system-filesystem-type-values"></a>

`system.filesystem.type` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `exfat` | exfat | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `ext4` | ext4 | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `fat32` | fat32 | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `hfsplus` | hfsplus | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `ntfs` | ntfs | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `refs` | refs | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.filesystem.lock.count`

<!-- semconv metric.system.filesystem.lock.count -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.filesystem.lock.count` | UpDownCounter | `{lock}` | Filesystem lock counts. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`file.lock.mechanism`](/docs/registry/file/README.md#file.lock.mechanism) | ![Development](https://img.shields.io/badge/-development-blue) | `Recommended` | string | The lock mechanism such as noted by [POSIX](https://pubs.opengroup.org/onlinepubs/9699919799/functions/fcntl.html) | `POSIX`; `FLOCK`; `DELEG`; `LEASE` |
| [`file.lock.mode`](/docs/registry/file/README.md#file.lock.mode) | ![Development](https://img.shields.io/badge/-development-blue) | `Recommended` | string | Mode of lock or operation such as documented by [POSIX](https://pubs.opengroup.org/onlinepubs/9699919799/functions/fcntl.html) | `ADVISORY`; `MANDATORY`; `BREAKING`; `ACTIVE`; `BREAKER` |
| [`file.lock.type`](/docs/registry/file/README.md#file.lock.type) | ![Development](https://img.shields.io/badge/-development-blue) | `Recommended` | string | The lock type as represented by i.e. [POSIX](https://pubs.opengroup.org/onlinepubs/9699919799/functions/fcntl.html)'s l_type. | `read` [(see more)](#file-lock-type-values) |
| [`system.device.name`](/docs/registry/system/README.md#system.device.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | OS-specific identifier for the device where the file resides. | `08:01` |

---

<a id="file-lock-type-values"></a>

`file.lock.type` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `read` | read | ![Development](https://img.shields.io/badge/-development-blue) |
| `write` | write | ![Development](https://img.shields.io/badge/-development-blue) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

## Network metrics

**Description:** System level network metrics captured under the namespace `system.network`.

### Metric: `system.network.packet.dropped`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.network.packet.dropped -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.network.packet.dropped` | Counter | `{packet}` | Count of packets that are dropped or discarded even though there was no error. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Measured as:

- Linux: the `drop` column in `/proc/net/dev` ([source](https://web.archive.org/web/20180321091318/http://www.onlamp.com/pub/a/linux/2000/11/16/LinuxAdmin.html))
- Windows: [`InDiscards`/`OutDiscards`](https://docs.microsoft.com/windows/win32/api/netioapi/ns-netioapi-mib_if_row2)
  from [`GetIfEntry2`](https://docs.microsoft.com/windows/win32/api/netioapi/nf-netioapi-getifentry2)

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`network.interface.name`](/docs/registry/network/README.md#network.interface.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The network interface name. | `lo`; `eth0` |
| [`network.io.direction`](/docs/registry/network/README.md#network.io.direction) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The direction of traffic from the perspective of the observing host's physical or virtual network interface. It should not be used to represent the logical direction of a stateful connection or network flow. | `transmit` [(see more)](#network-io-direction-values) |

---

<a id="network-io-direction-values"></a>

`network.io.direction` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `receive` | receive | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `transmit` | transmit | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.network.packet.count`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.network.packet.count -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.network.packet.count` | Counter | `{packet}` | The number of packets transferred. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`network.io.direction`](/docs/registry/network/README.md#network.io.direction) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The direction of traffic from the perspective of the observing host's physical or virtual network interface. It should not be used to represent the logical direction of a stateful connection or network flow. | `transmit` [(see more)](#network-io-direction-values) |
| [`system.device.name`](/docs/registry/system/README.md#system.device.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The OS level identifier for a device, such as disk, partition or network interface. | `/dev/sda`; `eth0`; `\network-drive` |

---

<a id="network-io-direction-values"></a>

`network.io.direction` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `receive` | receive | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `transmit` | transmit | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.network.errors`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.network.errors -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.network.errors` | Counter | `{error}` | Count of network errors detected. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Measured as:

- Linux: the `errs` column in `/proc/net/dev` ([source](https://web.archive.org/web/20180321091318/http://www.onlamp.com/pub/a/linux/2000/11/16/LinuxAdmin.html)).
- Windows: [`InErrors`/`OutErrors`](https://docs.microsoft.com/windows/win32/api/netioapi/ns-netioapi-mib_if_row2)
  from [`GetIfEntry2`](https://docs.microsoft.com/windows/win32/api/netioapi/nf-netioapi-getifentry2).

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`network.interface.name`](/docs/registry/network/README.md#network.interface.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The network interface name. | `lo`; `eth0` |
| [`network.io.direction`](/docs/registry/network/README.md#network.io.direction) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The direction of traffic from the perspective of the observing host's physical or virtual network interface. It should not be used to represent the logical direction of a stateful connection or network flow. | `transmit` [(see more)](#network-io-direction-values) |

---

<a id="network-io-direction-values"></a>

`network.io.direction` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `receive` | receive | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `transmit` | transmit | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.network.io`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.network.io -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.network.io` | Counter | `By` | The number of bytes transmitted and received. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`network.interface.name`](/docs/registry/network/README.md#network.interface.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The network interface name. | `lo`; `eth0` |
| [`network.io.direction`](/docs/registry/network/README.md#network.io.direction) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The direction of traffic from the perspective of the observing host's physical or virtual network interface. It should not be used to represent the logical direction of a stateful connection or network flow. | `transmit` [(see more)](#network-io-direction-values) |

---

<a id="network-io-direction-values"></a>

`network.io.direction` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `receive` | receive | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `transmit` | transmit | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.network.connection.count`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.network.connection.count -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.network.connection.count` | UpDownCounter | `{connection}` | The number of connections. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`network.connection.state`](/docs/registry/network/README.md#network.connection.state) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The state of network connection [1] | `close_wait` [(see more)](#network-connection-state-values) |
| [`network.interface.name`](/docs/registry/network/README.md#network.interface.name) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The network interface name. | `lo`; `eth0` |
| [`network.transport`](/docs/registry/network/README.md#network.transport) | ![Stable](https://img.shields.io/badge/-stable-lightgreen) | `Recommended` | string | [OSI transport layer](https://wikipedia.org/wiki/Transport_layer), [IANA protocol number](https://www.iana.org/assignments/protocol-numbers) keyword for IP packets, or [inter-process communication method](https://wikipedia.org/wiki/Inter-process_communication). [2] | `tcp`; `udp`; `icmp` [(see more)](#network-transport-values) |

**[1] `network.connection.state`:** Connection states are defined as part of the [rfc9293](https://datatracker.ietf.org/doc/html/rfc9293#section-3.3.2)

**[2] `network.transport`:** The value SHOULD be normalized to lowercase.

For IP packets, well-known values are IANA protocol-number
keywords, lowercased
([Assigned Internet Protocol Numbers](https://www.iana.org/assignments/protocol-numbers))
from the IPv4 `Protocol` or IPv6 `Next Header` field. `ipv4` and
`ipv6` mean IP-in-IP encapsulation, not `network.type`. `pipe`,
`unix`, and `quic` are not IANA protocol numbers.

Consider always setting the transport when setting a port number, since
a port number is ambiguous without knowing the transport. For example
different processes could be listening on TCP port 12345 and UDP port 12345.

If the instrumentation unwraps IP-in-IP, GRE, or ESP, it SHOULD set
`network.transport` to the inner protocol. Otherwise it MAY emit
`ipv4`, `ipv6`, `gre`, or `esp`.

---

<a id="network-connection-state-values"></a>

`network.connection.state` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `close_wait` | close_wait | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `closed` | closed | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `closing` | closing | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `established` | established | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `fin_wait_1` | fin_wait_1 | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `fin_wait_2` | fin_wait_2 | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `last_ack` | last_ack | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `listen` | listen | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `syn_received` | syn_received | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `syn_sent` | syn_sent | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `time_wait` | time_wait | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

---

<a id="network-transport-values"></a>

`network.transport` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `ah` | IPsec AH (IANA protocol 51) | ![Development](https://img.shields.io/badge/-development-blue) |
| `dccp` | DCCP (IANA protocol 33) | ![Development](https://img.shields.io/badge/-development-blue) |
| `eigrp` | EIGRP (IANA protocol 88) | ![Development](https://img.shields.io/badge/-development-blue) |
| `esp` | IPsec ESP (IANA protocol 50) | ![Development](https://img.shields.io/badge/-development-blue) |
| `gre` | GRE (IANA protocol 47) | ![Development](https://img.shields.io/badge/-development-blue) |
| `icmp` | ICMP (IANA protocol 1) | ![Development](https://img.shields.io/badge/-development-blue) |
| `igmp` | IGMP (IANA protocol 2) | ![Development](https://img.shields.io/badge/-development-blue) |
| `ipv4` | IPv4 encapsulation / IP-in-IP (IANA protocol 4). | ![Development](https://img.shields.io/badge/-development-blue) |
| `ipv6` | IPv6 encapsulation (IANA protocol 41). | ![Development](https://img.shields.io/badge/-development-blue) |
| `ipv6-icmp` | ICMPv6 (IANA protocol 58, keyword IPv6-ICMP) | ![Development](https://img.shields.io/badge/-development-blue) |
| `ospfigp` | OSPF (IANA protocol 89, keyword OSPFIGP) | ![Development](https://img.shields.io/badge/-development-blue) |
| `pim` | PIM (IANA protocol 103) | ![Development](https://img.shields.io/badge/-development-blue) |
| `pipe` | Named or anonymous pipe. Not IANA protocol 131 (Private IP Encapsulation within IP). | ![Stable](https://img.shields.io/badge/-stable-lightgreen) |
| `quic` | QUIC transport protocol. Not an IANA protocol number; QUIC typically runs over UDP. | ![Stable](https://img.shields.io/badge/-stable-lightgreen) |
| `sctp` | SCTP (IANA protocol 132) | ![Development](https://img.shields.io/badge/-development-blue) |
| `tcp` | TCP (IANA protocol 6) | ![Stable](https://img.shields.io/badge/-stable-lightgreen) |
| `udp` | UDP (IANA protocol 17) | ![Stable](https://img.shields.io/badge/-stable-lightgreen) |
| `unix` | UNIX domain socket | ![Stable](https://img.shields.io/badge/-stable-lightgreen) |
| `vrrp` | VRRP (IANA protocol 112) | ![Development](https://img.shields.io/badge/-development-blue) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

## Aggregate system process metrics

**Description:** System level aggregate process metrics captured under the namespace `system.process`.
For metrics at the individual process level, see [process metrics](process-metrics.md).

### Metric: `system.process.count`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.process.count -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.process.count` | UpDownCounter | `{process}` | Total number of processes in each state. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`process.state`](/docs/registry/process/README.md#process.state) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The process state, e.g., [Linux Process State Codes](https://man7.org/linux/man-pages/man1/ps.1.html#PROCESS_STATE_CODES) | `running` [(see more)](#process-state-values) |

---

<a id="process-state-values"></a>

`process.state` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `defunct` | defunct | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `running` | running | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `sleeping` | sleeping | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `stopped` | stopped | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.process.created`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.process.created -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.process.created` | Counter | `{process}` | Total number of processes created over uptime of the host. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.process.limit`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.process.limit -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.process.limit` | UpDownCounter | `{thread}` | The maximum number of concurrent processes/tasks allowed by the operating system. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** On Linux, this corresponds to `/proc/sys/kernel/pid_max` or `/proc/sys/kernel/threads-max`.
A per-user process limit may also be retrieved via `getrlimit(RLIMIT_NPROC)`.
On BSD-like systems, this corresponds to `sysctl kern.maxproc`. This metric is unsupported on Windows systems.

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

## `system.memory.{os}.` - OS Specific System Memory Metrics

Instrument names for system level metrics that have different and conflicting
meaning across multiple OSes should be prefixed with `system.{os}.` and
follow the hierarchies listed above for different entities like CPU, memory,
and network.

For example, [UNIX load
average](https://wikipedia.org/wiki/Load_(computing)) over a given
interval is not well standardized and its value across different UNIX like
OSes may vary despite being under similar load:

> Without getting into the vagaries of every Unix-like operating system in
> existence, the load average more or less represents the average number of
> processes that are in the running (using the CPU) or runnable (waiting for
> the CPU) states. One notable exception exists: Linux includes processes in
> uninterruptible sleep states, typically waiting for some I/O activity to
> complete. This can markedly increase the load average on Linux systems.

([source of
quote](https://github.com/torvalds/linux/blob/e4cbce4d131753eca271d9d67f58c6377f27ad21/kernel/sched/loadavg.c#L11-L18),
[Linux source
code](https://github.com/torvalds/linux/blob/e4cbce4d131753eca271d9d67f58c6377f27ad21/kernel/sched/loadavg.c#L11-L18))

An instrument for load average over 1 minute on Linux could be named
`system.linux.cpu.load_1m`, reusing the `cpu` name proposed above and having
an `{os}` prefix to split this metric across OSes.

[DocumentStatus]: https://opentelemetry.io/docs/specs/otel/document-status/
[MetricRecommended]: /docs/general/metric-requirement-level.md#recommended

### Metric: `system.memory.linux.available`

<!-- markdownlint-disable -->
<!-- semconv metric.system.memory.linux.available -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.linux.available` | UpDownCounter | `By` | An estimate of how much memory is available for starting new applications, without causing swapping. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** This is equivalent to the `system.memory.usage` metric with `state=available`.
Linux starting from 3.14 exports "available" memory. It takes "free" memory as a baseline, and then factors in kernel-specific values.
This is supposed to be more accurate than just "free" memory.
For reference, see the calculations [here](https://superuser.com/a/980821?link-check=no&last-validated=2026-11-04).
See also `MemAvailable` in [/proc/meminfo](https://man7.org/linux/man-pages/man5/proc.5.html).

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->
<!-- markdownlint-restore-->

### Metric: `system.memory.linux.buffers`

<!-- semconv metric.system.memory.linux.buffers -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

This metric is [opt-in](/docs/general/signal-requirement-level.md#opt-in).

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.linux.buffers` | UpDownCounter | `By` | Memory used by kernel buffers. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Equivalent of `buffers` from [`free` command](https://man7.org/linux/man-pages/man1/free.1.html) or
`Buffers` from [`/proc/meminfo`](https://man7.org/linux/man-pages/man5/proc.5.html).

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.memory.linux.cached`

<!-- semconv metric.system.memory.linux.cached -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

This metric is [opt-in](/docs/general/signal-requirement-level.md#opt-in).

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.linux.cached` | UpDownCounter | `By` | Memory used by the page cache. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Corresponds to `Cached` from [`/proc/meminfo`](https://man7.org/linux/man-pages/man5/proc.5.html).
Note that the `cache` column of the [`free` command](https://man7.org/linux/man-pages/man1/free.1.html)
also includes reclaimable slab memory (`SReclaimable`), which is reported by `system.memory.linux.slab.usage`.

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.memory.linux.free`

<!-- semconv metric.system.memory.linux.free -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

This metric is [opt-in](/docs/general/signal-requirement-level.md#opt-in).

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.linux.free` | UpDownCounter | `By` | Physical memory left completely unused by the system, excluding memory used by buffers and the page cache. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Equivalent of `free` from [`free` command](https://man7.org/linux/man-pages/man1/free.1.html) or
`MemFree` from [`/proc/meminfo`](https://man7.org/linux/man-pages/man5/proc.5.html).
This value does not reflect the memory available for starting new applications, see `system.memory.linux.available` instead.

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.memory.linux.hugepages.limit`

<!-- semconv metric.system.memory.linux.hugepages.limit -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.linux.hugepages.limit` | UpDownCounter | `{page}` | Total number of hugepages available. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.memory.linux.hugepages.page_size`

<!-- semconv metric.system.memory.linux.hugepages.page_size -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.linux.hugepages.page_size` | UpDownCounter | `By` | System hugepage size in bytes. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.memory.linux.hugepages.reserved`

<!-- semconv metric.system.memory.linux.hugepages.reserved -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.linux.hugepages.reserved` | UpDownCounter | `{page}` | Number of reserved hugepages. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Hugepages for which a commitment to allocate has been made, but no allocation has yet been made.
This is reported as a separate metric rather than a `usage` state because reserved pages are already counted in `free` pages.
They represent a subset of free pages that cannot be used for non-reserved allocations.

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.memory.linux.hugepages.surplus`

<!-- semconv metric.system.memory.linux.hugepages.surplus -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.linux.hugepages.surplus` | UpDownCounter | `{page}` | Number of surplus hugepages. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Overcommitted hugepages beyond the persistent pool.
This is reported as a separate metric rather than a `usage` state because surplus pages can be in either `used` or `free` state.
Including them in `usage` would break the convention that `usage` states sum to the `limit`.

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.memory.linux.hugepages.usage`

<!-- semconv metric.system.memory.linux.hugepages.usage -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.linux.hugepages.usage` | UpDownCounter | `{page}` | Number of hugepages in use by state. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`system.memory.linux.hugepages.state`](/docs/registry/system/README.md#system.memory.linux.hugepages.state) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The Linux HugePages memory state | `free`; `used` [(see more)](#system-memory-linux-hugepages-state-values) |

---

<a id="system-memory-linux-hugepages-state-values"></a>

`system.memory.linux.hugepages.state` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `free` | free | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `used` | used | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.memory.linux.hugepages.utilization`

<!-- semconv metric.system.memory.linux.hugepages.utilization -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.linux.hugepages.utilization` | Gauge | `1` | Percentage of hugepages in use by state. | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`system.memory.linux.hugepages.state`](/docs/registry/system/README.md#system.memory.linux.hugepages.state) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The Linux HugePages memory state | `free`; `used` [(see more)](#system-memory-linux-hugepages-state-values) |

---

<a id="system-memory-linux-hugepages-state-values"></a>

`system.memory.linux.hugepages.state` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `free` | free | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `used` | used | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.memory.linux.shared`

<!-- semconv metric.system.memory.linux.shared -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

This metric is [opt-in](/docs/general/signal-requirement-level.md#opt-in).

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.linux.shared` | UpDownCounter | `By` | Shared memory used (mostly by tmpfs). [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Equivalent of `shared` from [`free` command](https://man7.org/linux/man-pages/man1/free.1.html) or
`Shmem` from [`/proc/meminfo`](https://man7.org/linux/man-pages/man5/proc.5.html)"

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.memory.linux.slab.usage`

This metric is [recommended][MetricRecommended].

<!-- semconv metric.system.memory.linux.slab.usage -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.linux.slab.usage` | UpDownCounter | `By` | Reports the memory used by the Linux kernel for managing caches of frequently used objects. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** The sum over the `reclaimable` and `unreclaimable` state values in `memory.linux.slab.usage` SHOULD be equal to the total slab memory available on the system.
Note that the total slab memory is not constant and may vary over time.
See also the [Slab allocator](https://blogs.oracle.com/linux/post/understanding-linux-kernel-memory-statistics) and `Slab` in [/proc/meminfo](https://man7.org/linux/man-pages/man5/proc.5.html).

**Attributes:**

| Key | Stability | [Requirement Level](https://opentelemetry.io/docs/specs/semconv/general/attribute-requirement-level/) | Value Type | Description | Example Values |
| --- | --- | --- | --- | --- | --- |
| [`system.memory.linux.slab.state`](/docs/registry/system/README.md#system.memory.linux.slab.state) | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) | `Recommended` | string | The Linux Slab memory state | `reclaimable`; `unreclaimable` [(see more)](#system-memory-linux-slab-state-values) |

---

<a id="system-memory-linux-slab-state-values"></a>

`system.memory.linux.slab.state` has the following list of well-known values. If one of them applies, then the respective value MUST be used; otherwise, a custom value MAY be used.

| Value | Description | Stability |
| --- | --- | --- |
| `reclaimable` | reclaimable | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |
| `unreclaimable` | unreclaimable | ![Release Candidate](https://img.shields.io/badge/-rc-mediumorchid) |

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

## Linux Pressure Stall Information (PSI) metrics

[Pressure Stall Information (PSI)](https://docs.kernel.org/accounting/psi.html) is a Linux
kernel feature (available since Linux 4.20) that measures the time tasks are stalled due to
contention on CPU, memory, IO and IRQ. It is read from the `/proc/pressure/` files.

For each resource, the `some` line reports the time in which at least some tasks were stalled
and the `full` line the time in which all non-idle tasks were stalled simultaneously. The `full`
time is a subset of the `some` time, so they are reported as separate metrics.

These metrics capture the cumulative `total` field. The share of time tasks were stalled over a
time window can be computed as the rate of these metrics.

### Metric: `system.cpu.linux.pressure.some_time`

<!-- semconv metric.system.cpu.linux.pressure.some_time -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

This metric is [opt-in](/docs/general/signal-requirement-level.md#opt-in).

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.cpu.linux.pressure.some_time` | Counter | `s` | Total time in which at least some runnable tasks were delayed due to a lack of CPU. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Read from the `total` field of the `some` line in `/proc/pressure/cpu`, which is reported in microseconds and SHOULD be converted to seconds.
See Linux [Pressure Stall Information (PSI)](https://docs.kernel.org/accounting/psi.html) for details.

The kernel also reports a `full` line for CPU, but it is undefined at the system level and always zero, so no `full` metric is defined for CPU.

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.io.linux.pressure.full_time`

<!-- semconv metric.system.io.linux.pressure.full_time -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

This metric is [opt-in](/docs/general/signal-requirement-level.md#opt-in).

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.io.linux.pressure.full_time` | Counter | `s` | Total time in which all non-idle tasks were stalled simultaneously waiting for IO. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Read from the `total` field of the `full` line in `/proc/pressure/io`, which is reported in microseconds and SHOULD be converted to seconds.
See Linux [Pressure Stall Information (PSI)](https://docs.kernel.org/accounting/psi.html) for details.

The `full` time is a subset of the time reported by `system.io.linux.pressure.some_time`.

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.io.linux.pressure.some_time`

<!-- semconv metric.system.io.linux.pressure.some_time -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

This metric is [opt-in](/docs/general/signal-requirement-level.md#opt-in).

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.io.linux.pressure.some_time` | Counter | `s` | Total time in which at least some non-idle tasks were stalled waiting for IO. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Read from the `total` field of the `some` line in `/proc/pressure/io`, which is reported in microseconds and SHOULD be converted to seconds.
See Linux [Pressure Stall Information (PSI)](https://docs.kernel.org/accounting/psi.html) for details.

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.irq.linux.pressure.full_time`

<!-- semconv metric.system.irq.linux.pressure.full_time -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

This metric is [opt-in](/docs/general/signal-requirement-level.md#opt-in).

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.irq.linux.pressure.full_time` | Counter | `s` | Total time in which all non-idle tasks were stalled due to IRQ or softirq handling. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Read from the `total` field of the `full` line in `/proc/pressure/irq`, which is reported in microseconds and SHOULD be converted to seconds.
See Linux [Pressure Stall Information (PSI)](https://docs.kernel.org/accounting/psi.html) for details.

IRQ pressure only reports a `full` line. `/proc/pressure/irq` is only available on kernels built with `CONFIG_IRQ_TIME_ACCOUNTING` (Linux 6.1 or later).

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.memory.linux.pressure.full_time`

<!-- semconv metric.system.memory.linux.pressure.full_time -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

This metric is [opt-in](/docs/general/signal-requirement-level.md#opt-in).

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.linux.pressure.full_time` | Counter | `s` | Total time in which all non-idle tasks were stalled simultaneously due to a lack of memory. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Read from the `total` field of the `full` line in `/proc/pressure/memory`, which is reported in microseconds and SHOULD be converted to seconds.
See Linux [Pressure Stall Information (PSI)](https://docs.kernel.org/accounting/psi.html) for details.

The `full` time is a subset of the time reported by `system.memory.linux.pressure.some_time`.

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->

### Metric: `system.memory.linux.pressure.some_time`

<!-- semconv metric.system.memory.linux.pressure.some_time -->
<!-- NOTE: THIS TEXT IS AUTOGENERATED. DO NOT EDIT BY HAND. -->
<!-- see templates/registry/markdown/snippet.md.j2 -->
<!-- prettier-ignore-start -->

This metric is [opt-in](/docs/general/signal-requirement-level.md#opt-in).

| Name | Instrument Type | Unit (UCUM) | Description | Stability | Entity Associations |
| -------- | --------------- | ----------- | -------------- | --------- | ------ |
| `system.memory.linux.pressure.some_time` | Counter | `s` | Total time in which at least some non-idle tasks were stalled due to a lack of memory. [1] | ![Development](https://img.shields.io/badge/-development-blue) | [`host`](/docs/registry/host/entities.md#host) |

**[1]:** Read from the `total` field of the `some` line in `/proc/pressure/memory`, which is reported in microseconds and SHOULD be converted to seconds.
See Linux [Pressure Stall Information (PSI)](https://docs.kernel.org/accounting/psi.html) for details.

<!-- prettier-ignore-end -->
<!-- END AUTOGENERATED TEXT -->
<!-- endsemconv -->
