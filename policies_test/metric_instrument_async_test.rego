package after_resolution

import future.keywords

test_fails_when_histogram_marked_async if {
    findings := deny with input as {"registry": {
        "metrics": [
            {
                "name": "test.duration",
                "brief": "Test duration.",
                "instrument": "histogram",
                "annotations": {"code_generation": {"metric_instrument_async": true}},
            },
        ],
    }}
    count(findings) == 1
    some f in findings
    f.id == "metric_async_histogram"
    f.signal_type == "metric"
    f.signal_name == "test.duration"
}

test_passes_when_non_histogram_marked_async if {
    count(deny) == 0 with input as {"registry": {
        "metrics": [
            {
                "name": "test.counter",
                "brief": "Test counter.",
                "instrument": "counter",
                "annotations": {"code_generation": {"metric_instrument_async": true}},
            },
            {
                "name": "test.updowncounter",
                "brief": "Test updowncounter.",
                "instrument": "updowncounter",
                "annotations": {"code_generation": {"metric_instrument_async": true}},
            },
            {
                "name": "test.gauge",
                "brief": "Test gauge.",
                "instrument": "gauge",
                "annotations": {"code_generation": {"metric_instrument_async": true}},
            },
        ],
    }}
}

test_passes_when_histogram_not_marked_async if {
    count(deny) == 0 with input as {"registry": {
        "metrics": [
            {
                "name": "test.duration",
                "brief": "Test duration.",
                "instrument": "histogram",
            },
            {
                "name": "test.duration.explicit_false",
                "brief": "Test duration.",
                "instrument": "histogram",
                "annotations": {"code_generation": {"metric_instrument_async": false}},
            },
        ],
    }}
}
