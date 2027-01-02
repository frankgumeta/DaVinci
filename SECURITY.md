# Security policy

## Supported versions

| Version | Supported |
|---|---|
| 2.0.x | Planned once the stable release is published |
| 1.4.x | Yes |
| 1.3.x and earlier | No |

## Reporting a vulnerability

Report suspected vulnerabilities through GitHub's private vulnerability reporting
flow in the repository Security section. Do not publish exploit details in a public
issue before a fix is available.

Include the affected version, supported iOS version, reproduction steps, impact,
and any suggested mitigation. Reports involving remote-image validation, resource
exhaustion, cache isolation, or concurrency safety should include representative
payload and loader details when it is safe to share them.

The maintainer will acknowledge the report, assess severity, and coordinate a
fix on the affected supported line, including a compatibility-preserving 1.4.x
patch when the LTS line is affected. No fixed response time is promised by this
independently maintained project.
