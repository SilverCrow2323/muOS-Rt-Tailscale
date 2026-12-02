# Rt:Tailscale Configuration Input Limit

The private `rt.conf` file is a small key/value settings document, not a general-purpose data store. The service now accepts only a regular file up to 64 KiB before reading or rewriting it. The existing symlink checks, mode 0600, temporary-file replacement and control-character rejection remain in force.

An oversized or non-regular configuration fails closed; the service does not truncate it or attempt to salvage values. Back up the configuration before manually repairing a rejected file.

The shell regression creates an oversized fixture and verifies that `conf get` refuses it. This is a host shell test, not a Tailscale network or muOS device test.
