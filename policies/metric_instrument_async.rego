package after_resolution

import rego.v1

# Histograms have no asynchronous counterpart, so they must not be marked with metric_instrument_async.
deny contains finding if {
    some metric in input.registry.metrics
    metric.annotations.code_generation.metric_instrument_async == true
    metric.instrument == "histogram"

    finding := {
        "id": "metric_async_histogram",
        "context": {},
        "message": sprintf("Metric '%s' is a histogram and can't be marked with `metric_instrument_async`.", [metric.name]),
        "level": "violation",
        "signal_type": "metric",
        "signal_name": metric.name,
    }
}
