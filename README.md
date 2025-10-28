# ECO Buffer Seeding (TCL Automation)

Automated **buffer seeding ECO** to mitigate setup/hold timing violations in a Cadence Innovus/Tempus flow.
The script scans violating endpoints, inserts seed buffers close to sinks using `ecoAddRepeater`, refines placement, routes, and re-times.

> Works with: **Innovus 20.x/21.x+** (requires CTS/post-route database) and **Tempus** (optional for CSV input).
