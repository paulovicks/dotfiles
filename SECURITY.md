# Security Policy

## Supported Versions

Security updates are applied only to the latest release or active major version listed below. Older versions do not receive backported fixes.

| Version | Supported          |
| ------- | ------------------ |
| 0.1.0     | :white_check_mark: |
| < 1.0   | :x:                |

## Reporting a Vulnerability

**Please do not report security vulnerabilities through public GitHub issues, discussions, or pull requests.**

Instead, please report them privately using GitHub's built-in **Private Vulnerability Reporting**:

1. Navigate to the **Security** tab of this repository.
2. Click **Advisories** in the left sidebar.
3. Click **Report a vulnerability** to open a private security advisory.

If you are unable to use GitHub's private reporting form, you may contact the maintainers directly at **[security@paulovicks.com]** (PGP key available upon request).

### What to Include

To help reproduce and triage the issue quickly, please include:

* **Description:** A clear summary of the vulnerability and its potential impact.
* **Affected Versions / Components:** The specific version, branch, or file path affected.
* **Reproduction Steps:** Step-by-step instructions, configuration details, or a minimal proof-of-concept (PoC).
* **Suggested Remediation:** Any ideas on how to fix or mitigate the issue (optional).

## Disclosure & Response Timeline

* **Acknowledgment:** Within **3 business days** of submission.
* **Initial Triage & Assessment:** Within **7 business days**, including confirmation of reproducibility and severity.
* **Remediation & Coordinated Disclosure:** Once a fix is tested and released, we will publish a GitHub Security Advisory and credit the reporter (unless anonymity is requested). Please allow reasonable time for a patch before publicly disclosing details.

## Out of Scope

The following are generally considered out of scope unless they demonstrate a concrete, exploitable security impact:

* Findings from automated scanners without a verified proof-of-concept.
* Denial-of-service (DoS) issues requiring unrealistic resource exhaustion.
* Issues in third-party dependencies that do not affect this project's execution path.
* Missing hardening headers or best-practice recommendations without an exploitable flaw.
