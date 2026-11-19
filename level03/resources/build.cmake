# level03 - payload dropped into /var/lib/burbclave/staging/build.cmake
# Executed by `cmake` through include(${RESOLVED_BUILD_PATH}/build.cmake)
# on behalf of the account that runs the build (flag03).
#
# Run order on the VM:
#   1. execute_process(COMMAND id ...) -> proves the effective uid is flag03
#   2. the copy below -> /tmp/flag03.txt holds the protected flag
# The copy must be run through a shell, because `cat file > out` is a shell
# redirection, not a program invocation.
execute_process(COMMAND id OUTPUT_VARIABLE UID_OUTPUT)
file(WRITE /tmp/flag03_proof.txt "${UID_OUTPUT}")
execute_process(COMMAND /bin/sh -c "cat /home/flag03/.flag > /tmp/flag03.txt")
