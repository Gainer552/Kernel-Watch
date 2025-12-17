Kernel Watch

Kernel Watch is a lightweight, terminal-based Linux monitoring tool that
observes kernel activity in real time by passively reading kernel counters.
It is designed to surface anomalous or suspicious kernel behavior that is
not easily visible through traditional userland monitoring tools.

The tool operates entirely from user space and does not load kernel modules,
attach probes, or modify kernel behavior in any way.


Overview

Modern monitoring tools primarily focus on userland activity: processes,
CPU utilization, memory usage, and I/O attributed to applications.
Kernel Watch addresses a different question:

    "Is the kernel doing work that cannot be plausibly explained
     by normal system activity?"

By tracking relationships between kernel counters and flagging situations
where individual counters move in isolation, Kernel Watch highlights
conditions that may indicate abnormal scheduling behavior, stealthy kernel
activity, or hidden execution paths.


Key Characteristics

- Passive observation only (read-only access to /proc).
- No kernel entry, probes, or instrumentation.
- Real-time, continuously updating table (htop-style).
- Color-coded status indicators.
- Optional persistent logging for forensic analysis.
- Safe to run on production systems.


What Kernel Watch Monitors

Kernel Watch samples the following kernel interfaces:

- /proc/stat
- /proc/vmstat

Tracked signals include:

- CPU active time
- Context switches
- Interrupts
- Page faults
- Major page faults
- Page-in activity
- Page-out activity

The tool computes deltas between sampling intervals and evaluates whether
individual counters are increasing without corresponding related activity.


Isolation Detection Concept

Kernel Watch focuses on causality.

Under normal conditions, kernel counters move together in predictable ways.
For example:

- Context switches typically accompany CPU activity.
- Page-ins and page-outs correlate with I/O.
- Interrupts often correlate with workload or device activity.

When a counter increases in isolation (for example, context switches rising
while CPU activity and I/O remain flat), Kernel Watch flags this condition
as potentially anomalous.

This does not automatically indicate malicious behavior, but it does
indicate behavior that warrants explanation.


Security and Operational Use Cases

Kernel Watch is particularly useful in the following scenarios:

- Monitoring idle or low-activity systems.
- Post-incident validation ("is the system really clean?").
- Detecting stealthy kernel-level persistence mechanisms.
- Identifying abnormal kernel behavior that evades userland tools.
- Defensive threat hunting and anomaly triage.
- Teaching and understanding kernel behavior relationships.

The tool is intentionally designed as a signal generator and triage aid,
not as a standalone detection or prevention system.


Logging


Kernel Watch can log all observed data to a timestamped text file in the
current working directory.

The log file includes:
- Project and start metadata.
- Sampling interval.
- Per-interval timestamps.
- Counter name, current value, delta, and status.

This enables offline analysis, correlation with other logs, and forensic
review.


Usage

1. Ensure the script is executable: chmod +x kernelwatch.sh
2. Run the script: ./kernelwatch.sh
3. Observe the live terminal table.
4. Review the generated log file for historical analysis.


System Requirements

- Linux operating system.
- Bash shell.
- Read access to /proc/stat and /proc/vmstat.

No additional dependencies are required.


Design Philosophy

Kernel Watch follows three core principles:

1. Passive over active observation.
2. Relationship-based analysis rather than raw metrics.
3. Safety and stability over invasive introspection.

The tool deliberately avoids entering kernel space or altering system
execution paths in order to minimize risk and preserve system integrity.


Limitations

- Kernel Watch does not identify specific processes or attackers.
- It does not replace EDR, IDS, or kernel integrity monitoring.
- Anomalies flagged by the tool require human interpretation.
- Legitimate kernel behavior may occasionally appear anomalous.

Kernel Watch should be used as part of a broader monitoring and security
strategy.


Legal Disclaimer

Kernel Watch is provided "as is", without warranty of any kind, express or
implied. The authors and contributors assume no responsibility or liability
for the accuracy, reliability, or completeness of the information produced
by this tool.

This software is intended for informational and diagnostic purposes only.
It does not constitute security advice, guarantees of system integrity, or
assurances of compromise detection.

Use of this software is at your own risk. The authors shall not be held
liable for any direct, indirect, incidental, consequential, or other damages
arising from the use or misuse of this tool, including but not limited to
system failure, data loss, or security incidents.

By using Kernel Watch, you acknowledge and accept these terms.