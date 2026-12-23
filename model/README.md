# YAML model for semantic conventions

The YAML descriptions of semantic conventions contained in this directory are intended to
be used by the various OpenTelemetry language implementations to aid in automatic
generation of semantics-related code.

> [!NOTE]
>
> If you want to read the semantic conventions and not edit them, please see
> the generated Markdown output in the [docs](../docs/README.md) folder.

## Writing semantic conventions

Semantic conventions for the spec MUST adhere to the
[naming](../docs/general/naming.md),
[attribute requirement level](../docs/general/attribute-requirement-level.md),
and [requirement level](../docs/general/signal-requirement-level.md) conventions.

Refer to the [syntax](https://github.com/open-telemetry/weaver/blob/main/schemas/semconv-syntax.md)
for how to write the YAML files for semantic conventions and what the YAML properties mean.

A schema file for Visual Studio Code is configured in the `/.vscode/settings.json` of this
repository, enabling auto-completion and additional checks. Refer to
[the generator README](https://github.com/open-telemetry/weaver/blob/main/schemas/semconv-syntax.md) for what extension you need.

When defining semantic conventions, follow the [contributing guide](/CONTRIBUTING.md#1-modify-the-yaml-model):

- If new attributes are necessary, define them in the [attribute registry](/docs/registry/README.md).
  Attributes can only be defined inside groups with `attribute_group` type and with `id` starting with `registry.` prefix.
- Define new spans, metrics, events, resources, and other conventions using the appropriate group type. See
  [semantic convention groups](/docs/general/semantic-convention-groups.md) for more details.

## Annotations

Definitions in `model/` can carry `annotations` for metadata that is not a core schema property.
Annotations are used for:

1. Metadata that does not map to OTLP or OpenTelemetry API properties (for example, documentation or code-generation hints).
2. Metadata that maps to unstable OTLP or OpenTelemetry API properties.
3. Metadata specific to this repository.

Pull requests that introduce a new annotation SHOULD add it to the table below.

| Annotation | Meaning | Reference |
| --- | --- | --- |
| `advisory.opt_in` | Marks a metric as opt-in and renders an opt-in note in Markdown docs. | Defined in [signal requirement level](/docs/general/signal-requirement-level.md#opt-in); used in [metric_table.j2](/templates/registry/markdown/metric_table.j2) |
| `code_generation.metric_value_type` | Numeric value type (`int` or `double`) for a metric instrument. | Local to this repository; used by language codegen templates |
| `code_generation.metric_instrument_async` | When `true`, hints that an asynchronous instrument is preferred for a metric, renders a note in Markdown docs, and is forbidden on `histogram` metrics. | Local to this repository; used by language codegen templates and [metric_table.j2](/templates/registry/markdown/metric_table.j2); enforced by [metric_instrument_async.rego](/policies/metric_instrument_async.rego) |
| `code_generation.exclude` | Excludes a definition from generated code and generated-constant collision checks. | Defined in [Weaver Forge JQ filters](https://github.com/open-telemetry/weaver/blob/main/crates/weaver_forge/README.md#jq-filters-reference) and [naming policy](https://github.com/open-telemetry/opentelemetry-weaver-packages/blob/main/policies/check/naming_conventions/README.md) |
| `dependency_resolution.exclude` | Hides a definition from dependent registries while keeping it in the owning registry. | Defined in [Weaver v2 syntax](https://github.com/open-telemetry/weaver/blob/main/schemas/semconv-syntax.v2.md#dependency-resolution-annotations) |
| `duration.long_running` | Marks a span that may run for a long time, so its end can come long after its start. | Local to this repository; proposed in [#2133](https://github.com/open-telemetry/semantic-conventions/issues/2133), used by the [CI/CD spans](/docs/cicd/cicd-spans.md). Not rendered in Markdown docs. |
| `markdown.omit_enum_table` | Omits the generated enum values table in Markdown docs. | Defined in [Markdown templates](https://github.com/open-telemetry/opentelemetry-weaver-packages/blob/main/templates/docs/markdown/README.md#hiding-pinned-enum-tables) |
| `value.unbounded_size` | Marks an attribute with unbounded values; renders a size-limit warning and forbids `required` on signals or attribute groups. | Defined in [Defining attributes](/docs/how-to-write-conventions/README.md#defining-attributes) and [Markdown templates](https://github.com/open-telemetry/opentelemetry-weaver-packages/blob/main/templates/docs/markdown/README.md#unbounded-attribute-values) |
| `enum_fallback` | Names the fallback member ID of an enum (for example, `other` on `error.type`); omits the enum values table when the fallback is the only active member. | Local to this repository; used in [enum_macros.j2](/templates/registry/markdown/enum_macros.j2) |

## Generating Markdown

These YAML files are used by the make targets `registry-generation` and `table-generation` to generate consistently
formatted Markdown tables for all semantic conventions in the specification. Run it from the root of this repository using the command

```bash
make registry-generation table-generation
```

Or, for convenience, run

```bash
make generate-all
```

which executes both targets along with other Markdown generation targets that
update [areas](/AREAS.md) and GitHub area labels.

For more information, see [Weaver](https://github.com/open-telemetry/weaver)
as our code generation tool.

## Validating semantic conventions

Semantic conventions YAML files are validated by the `check-policies` make target for backward compatibility,
name formatting, and other policies.

You can run it with the following command:

```
make check-policies
```

See also:

* [Markdown Templates](../templates/registry/markdown)
* [Weaver Template Documentation](https://github.com/open-telemetry/weaver/blob/main/crates/weaver_forge/README.md)
* [Weaver Usage Documentation](https://github.com/open-telemetry/weaver/blob/main/docs/usage.md#weaver-registry-generate)
* [Code Generator Documentation](../docs/non-normative/code-generation.md)
