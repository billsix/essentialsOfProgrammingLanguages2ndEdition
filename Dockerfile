# Image for running the code of "Essentials of Programming Languages", 2nd
# edition: Fedora with every Scheme system Fedora packages. The book's code is
# not copied in; the Makefile mounts the repository at run time.
FROM registry.fedoraproject.org/fedora:45

# Package installation lives in entrypoint/0N-install-*.sh so the same packages
# can be installed on a bare Fedora host, not only during this build. Each
# script is bind-mounted into the RUN that uses it. The dnf cache mounts and
# keepcache are build plumbing that speeds rebuilds.
RUN --mount=type=bind,source=entrypoint/01-install-base.sh,target=/usr/local/bin/01-install-base.sh \
    --mount=type=cache,target=/var/cache/libdnf5 \
    --mount=type=cache,target=/var/lib/dnf \
    echo "keepcache=True" >> /etc/dnf/dnf.conf && \
    /usr/local/bin/01-install-base.sh

RUN --mount=type=bind,source=entrypoint/02-install-schemes.sh,target=/usr/local/bin/02-install-schemes.sh \
    --mount=type=cache,target=/var/cache/libdnf5 \
    --mount=type=cache,target=/var/lib/dnf \
    /usr/local/bin/02-install-schemes.sh

# Every system must answer its version command, or the build stops here.
RUN --mount=type=bind,source=entrypoint/scheme-versions.sh,target=/usr/local/bin/scheme-versions.sh \
    /usr/local/bin/scheme-versions.sh

CMD ["bash"]

# mdformat, the Markdown formatter `make format-markdown` runs (entrypoint/format-markdown.sh),
# in its own pinned venv: github.com/billsix/runClaudeInContainer
# tasks/reference/soft-line-length.md.
RUN --mount=type=bind,source=entrypoint/install-mdformat.sh,target=/usr/local/bin/install-mdformat.sh \
    --mount=type=bind,source=entrypoint/mdformat-requirements.txt,target=/usr/local/bin/mdformat-requirements.txt \
    /usr/local/bin/install-mdformat.sh
