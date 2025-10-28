# === ECO Buffer Seeding Configuration ===
namespace eval ::eco {
    variable BUFFER_CELL "BUFX4"
    variable INSERT_REL_DIST 0.10
    variable MAX_BUFFERS_PER_NET 2
    variable MIN_SLACK_THRESHOLD -0.01
    variable MODE "setup"          ;# setup | hold | both
    variable csv_file ""           ;# optional Tempus CSV
    variable EXCLUDE_NET_PATTERNS {clk* reset* scan*}
    variable DRY_RUN 0
    variable REPORT_DIR "eco_reports"
}
