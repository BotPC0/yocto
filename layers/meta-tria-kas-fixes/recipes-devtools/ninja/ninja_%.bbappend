# KAS 5.2 currently runs on Debian 13, whose Python 3.13 removed the deprecated
# pipes module. Ninja 1.11.1 only needs shell quoting, which shlex provides.
do_compile:prepend() {
    sed -i -e 's/^import pipes$/import shlex/' -e 's/pipes\.quote/shlex.quote/g' ${S}/configure.py
}
