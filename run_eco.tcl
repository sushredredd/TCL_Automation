# Entry point to run ECO buffer seeding
source [file join [file dirname [info script]] config.tcl]
source [file join [file dirname [info script]] utils.tcl]
source [file join [file dirname [info script]] seed_buffers_from_timing.tcl]

::eco::log "Start ECO Buffer Seeding"
::eco::run_seed_buffers
::eco::log "End ECO Buffer Seeding"
