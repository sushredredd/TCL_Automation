# === Utilities ===
namespace eval ::eco {
    variable _netBufferCount
    array set _netBufferCount {}

    proc log {msg} { puts "[clock format [clock seconds] -format {%H:%M:%S}] ECO: $msg" }
    proc ensureDir {dir} { if {![file isdirectory $dir]} { file mkdir $dir } }
    proc anyMatch {name patterns} { foreach p $patterns { if {[string match $p $name]} { return 1 } } ; return 0 }
    proc incNetCount {net} { variable _netBufferCount ; if {![info exists _netBufferCount($net)]} { set _netBufferCount($net) 0 } ; incr _netBufferCount($net) ; return $_netBufferCount($net) }
    proc getNetCount {net} { variable _netBufferCount ; if {![info exists _netBufferCount($net)]} { return 0 } ; return $_netBufferCount($net) }
}
