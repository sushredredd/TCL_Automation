# === Seed buffers from timing (Innovus) or CSV (Tempus) ===
proc ::eco::collect_endpoints_from_csv {csv_path} {
    set endpoints {}
    if {![file exists $csv_path]} { log "CSV not found: $csv_path" ; return $endpoints }
    set fh [open $csv_path r]
    set header [gets $fh]
    while {[gets $fh line] >= 0} {
        if {[string trim $line] eq ""} { continue }
        set cols [split $line ","]
        set ep   [string trim [lindex $cols 0]]
        set slack [string trim [lindex $cols 1]]
        lappend endpoints [list $ep $slack]
    }
    close $fh
    return $endpoints
}

proc ::eco::collect_endpoints_from_timing {} {
    variable MODE
    variable MIN_SLACK_THRESHOLD
    set endpoints {}

    if {$MODE eq "setup" || $MODE eq "both"} {
        set rpt [report_timing -max_paths 200 -delay_type max -nworst 200 -nosplit]
        foreach line [split $rpt "\n"] {
            if {[regexp {Endpoint:\s+(\S+)} $line -> ep]} { set pending_ep $ep }
            if {[info exists pending_ep] && [regexp {Slack.*?([+-]?[0-9.]+)} $line -> s]} {
                if {$s < $MIN_SLACK_THRESHOLD} {
                    lappend endpoints [list $pending_ep $s]
                }
                unset -nocomplain pending_ep
            }
        }
    }
    if {$MODE eq "hold" || $MODE eq "both"} {
        set rptH [report_timing -max_paths 200 -delay_type min -nworst 200 -nosplit]
        foreach line [split $rptH "\n"] {
            if {[regexp {Endpoint:\s+(\S+)} $line -> ep]} { set pending_ep $ep }
            if {[info exists pending_ep] && [regexp {Slack.*?([+-]?[0-9.]+)} $line -> s]} {
                if {$s < $MIN_SLACK_THRESHOLD} {
                    lappend endpoints [list $pending_ep $s]
                }
                unset -nocomplain pending_ep
            }
        }
    }
    return $endpoints
}

proc ::eco::get_net_of_pin {pin} {
    set n [dbGet [dbGet -p1 instTerms.name $pin].net.name]
    if {$n eq ""} { set n [dbGet [dbGet -p1 term.name $pin].net.name] }
    return $n
}

proc ::eco::insert_buffer_at_endpoint {endpoint} {
    variable BUFFER_CELL
    variable INSERT_REL_DIST
    variable MAX_BUFFERS_PER_NET
    variable EXCLUDE_NET_PATTERNS
    variable DRY_RUN

    set net [get_net_of_pin $endpoint]
    if {$net eq ""} { log "Skip: cannot resolve net for $endpoint" ; return "skip" }
    if {[anyMatch $net $EXCLUDE_NET_PATTERNS]} { log "Skip: excluded net $net" ; return "skip" }
    if {[getNetCount $net] >= $MAX_BUFFERS_PER_NET} { log "Skip: net cap reached $net" ; return "skip" }

    if {$DRY_RUN} {
        log "DRY: ecoAddRepeater -term $endpoint -relativeDistToSink $INSERT_REL_DIST -cell $BUFFER_CELL"
    } else {
        catch { setEcoMode -batchMode true }
        set cmd "ecoAddRepeater -term $endpoint -relativeDistToSink $INSERT_REL_DIST -cell $BUFFER_CELL"
        log $cmd
        if {[catch {eval $cmd} err]} { log "Fail: $err" ; return "fail" }
        incNetCount $net
    }
    return "ok"
}

proc ::eco::run_seed_buffers {} {
    variable REPORT_DIR
    variable csv_file
    ensureDir $REPORT_DIR
    set ts [clock format [clock seconds] -format "%Y%m%d_%H%M%S"]
    set rpt "$REPORT_DIR/eco_seed_buffers_$ts.rpt"

    if {$csv_file ne ""} {
        set endpoints [collect_endpoints_from_csv $csv_file]
    } else {
        set endpoints [collect_endpoints_from_timing]
    }

    set applied 0; set skipped 0; set failed 0
    foreach item $endpoints {
        lassign $item ep slack
        set rc [insert_buffer_at_endpoint $ep]
        if {$rc eq "ok"} { incr applied } elseif {$rc eq "skip"} { incr skipped } else { incr failed }
    }

    catch { refinePlace -incremental }
    catch { ecoRoute }
    set setup_rpt [timeDesign -postRoute -expandedViews -pathReports -outDir $REPORT_DIR -prefix setup_$ts]
    set hold_rpt  [timeDesign -postRoute -hold -expandedViews -pathReports -outDir $REPORT_DIR -prefix hold_$ts]

    set fh [open $rpt w]
    puts $fh "Applied: $applied  Skipped: $skipped  Failed: $failed"
    close $fh
    log "Summary written: $rpt"
}
