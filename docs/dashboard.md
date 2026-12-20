# Mini SOC Dashboard

All custom alerts share the rule group `mini_soc`, which makes them easy to isolate.

## Visualizations

Create each visualization from the Wazuh dashboard menu > **Explore** > **Visualize** > **Create visualization**, index pattern `wazuh-alerts-*`, and save it with the exact name below.

| Name | Type | Query | Configuration |
|---|---|---|---|
| Mini SOC - Total Alerts | Metric | `rule.groups:mini_soc` | Count |
| Mini SOC - High Severity Alerts | Metric | `rule.groups:mini_soc and rule.level >= 12` | Count |
| Mini SOC - Alerts Over Time | Area | `rule.groups:mini_soc` | X: Date histogram on `timestamp`; split series: Terms `rule.description`, size 10 |
| Mini SOC - Top Detections | Data table | `rule.groups:mini_soc` | Split rows: Terms `rule.id`, then Terms `rule.description`; metrics: Count, Max `rule.level` |
| Mini SOC - Alerts by Endpoint | Pie | `rule.groups:mini_soc` | Split slices: Terms `agent.name` |
| Mini SOC - MITRE Techniques | Horizontal bar | `rule.groups:mini_soc` | Y: Terms `rule.mitre.technique`, size 15 |
| Mini SOC - Honeypot Attackers | Data table | `rule.groups:cowrie` | Split rows: Terms `data.src_ip`; metrics: Count |
| Mini SOC - Honeypot Credentials | Data table | `rule.id:(100502 or 100504)` | Split rows: Terms `data.username`, then Terms `data.password` |
| Mini SOC - Honeypot Commands | Data table | `rule.id:100505` | Split rows: Terms `data.input`, size 20 |

## Dashboard

1. Menu > **Explore** > **Dashboards** > **Create new dashboard**.
2. Add all visualizations above.
3. Layout: metrics on the top row, alerts over time across the full width, then top detections and MITRE techniques side by side, then the three honeypot tables.
4. Save as **Mini SOC - Overview** with "Store time with dashboard" set to the last 24 hours.

## Export for the Repository

Menu > **Dashboards Management** > **Saved objects** > select the dashboard and its visualizations > **Export** with related objects included. Save the file as `dashboards/mini-soc-overview.ndjson` in this repository.

To restore on another Wazuh instance, use **Import** on the same page.
