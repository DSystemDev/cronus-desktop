# GScript for DIOS

`gs` is a port of the GScript3 scripting language to DIOS. It compiles and runs `.gs` scripts and `.gsc` bytecode files.

    gs hello.gs                 compile and run
    gs -c hello.gs              compile only, write hello.gsc (needs a read-write volume)
    gs hello.gsc                run compiled code
    gs hello.gs -- a b c        pass arguments: `args` is ["hello.gs", "a", "b", "c"]
