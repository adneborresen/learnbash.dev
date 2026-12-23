# Builds the learnbash guest: a 32-bit Alpine root filesystem packed as an
# initramfs, plus the kernel. Output (via `docker build --output`):
#   vmlinuz        - kernel (bzImage)
#   initrd.gz      - whole root filesystem (lives in RAM inside the VM)
#   packages.txt   - exact Alpine package versions inside the image
#   alpine-release - Alpine version
#
# The base image is pinned by digest. Alpine's package repositories only keep
# the latest build of each package in a stable branch, so package versions can
# still move forward (security fixes) between builds; packages.txt records
# exactly what each image contains.
ARG ALPINE=alpine:3.22.6@sha256:5291449c3df73caf6ed85e649dec1b9e818b39a5d8c871e97afc13e9cd5e8fa8

FROM ${ALPINE} AS rootfs
# GNU tools so learners use the same commands as on Ubuntu/Debian servers.
# Second group: archives, JSON, calculations, administration, and the network
# tools used against servers on the machine itself (it has no other network;
# dropbear is the SSH server, busybox-extras has a small web server).
# Third group: manual pages (mandoc is the `man` command).
RUN apk add --no-cache \
      linux-virt \
      bash bash-completion coreutils findutils grep sed gawk diffutils \
      less procps-ng ncurses ncurses-terminfo-base tree nano \
      \
      tar gzip patch bc jq sudo shadow lsof rsync cronie util-linux-misc flock \
      curl iproute2-ss openssh-client-default openssh-keygen openssh-sftp-server \
      dropbear busybox-extras tzdata tmux xz \
      \
      mandoc mandoc-apropos man-pages mandoc-doc \
      bash-doc coreutils-doc findutils-doc grep-doc sed-doc gawk-doc diffutils-doc \
      less-doc procps-ng-doc tree-doc nano-doc tar-doc gzip-doc patch-doc bc-doc \
      jq-doc sudo-doc shadow-doc lsof-doc rsync-doc cronie-doc util-linux-doc curl-doc openssh-doc \
      tmux-doc xz-doc
RUN adduser -D -s /bin/bash -h /home/learner learner \
 && passwd -d learner >/dev/null \
 && echo learnbash > /etc/hostname \
 && printf '%s\n' 'This is a new shell: the last one has ended (exit or Ctrl+D). Your files are still here.' > /etc/motd
COPY overlay/ /
# New users (useradd -m) get the same start files as the learner.
RUN mkdir -p /etc/skel && cp /home/learner/.bash* /etc/skel/ && chown -R learner:learner /home/learner
# Uncompressed manual pages make the whole snapshot (compressed as one piece)
# smaller. Only the pages for commands and a few overviews are kept.
RUN sh /usr/local/lib/learnbash/trim-image && rm /usr/local/lib/learnbash/trim-image
RUN chmod 755 /usr/local/lib/learnbash/* /etc/learnbash-init \
 && chmod 750 /etc/sudoers.d && chmod 440 /etc/sudoers.d/* \
 && chmod 700 /root \
 && mkdir /out \
 && apk info -v | sort > /out/packages.txt \
 # name, version, origin (source package), license, homepage, aports commit:
 # used for the licenses page and to collect the matching source code.
 && awk -v OFS='\t' ' \
      /^P:/ { p = substr($0, 3) } /^V:/ { v = substr($0, 3) } /^o:/ { o = substr($0, 3) } \
      /^L:/ { l = substr($0, 3) } /^U:/ { u = substr($0, 3) } /^c:/ { c = substr($0, 3) } \
      /^$/  { if (p != "") print p, v, o, l, u, c; p = v = o = l = u = c = "" } \
      END   { if (p != "") print p, v, o, l, u, c }' /lib/apk/db/installed \
    | sort > /out/packages.tsv \
 && cp /etc/alpine-release /out/alpine-release \
 # The kernel is shipped separately; modules/firmware are not needed (all
 # drivers we rely on are built in); the package manager only costs download
 # size (the VM has no network anyway).
 && mv /boot/vmlinuz-virt /out/vmlinuz \
 && rm -rf /boot /lib/modules /lib/firmware /usr/share/doc \
           /usr/share/info /var/cache/apk /etc/apk /lib/apk /sbin/apk /usr/lib/libapk.so*

FROM ${ALPINE} AS packer
RUN apk add --no-cache cpio gzip coreutils
COPY --from=rootfs / /rootfs
RUN mv /rootfs/out /out \
 && ln -sf /sbin/init /rootfs/init \
 # Fixed timestamps and sorted file list keep the archive stable across builds.
 && find /rootfs -exec touch -h -d @0 {} + \
 && cd /rootfs && find . -xdev | sort | cpio -o -H newc --quiet --reproducible \
    | gzip -9 -n > /out/initrd.gz

FROM scratch
COPY --from=packer /out/ /
