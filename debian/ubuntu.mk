# Launchpad-buildd-specific tweaks, gated on the derivative.ubuntu build
# profile that Launchpad injects. Included unconditionally from debian/rules
# and a no-op on Debian buildds.

ifneq (,$(filter derivative.ubuntu,$(DEB_BUILD_PROFILES)))

# Compiling the ggml-vulkan shader wrappers on riscv64 can exceed
# Launchpad's 25-hour build log inactivity window (a single translation
# unit like ggml-vulkan.cpp goes silent for hours), causing the builder
# to abort the job. Emit a heartbeat every 10 minutes so the builder
# considers the build alive.
ifeq ($(DEB_HOST_ARCH),riscv64)
LP_HEARTBEAT := 1
endif

endif

# Shell prefix pasted before dh_auto_build in debian/rules. On Launchpad
# riscv64 (LP_HEARTBEAT=1) it starts a 10-minute background heartbeat and
# installs an EXIT trap in the same shell, so the trap fires (and kills
# the heartbeat) whether dh_auto_build succeeds or fails. Empty on Debian
# and non-riscv64 Ubuntu buildds, so debian/rules reduces to a plain
# dh_auto_build invocation there.
UBUNTU_HEARTBEAT_WRAP :=
ifeq ($(LP_HEARTBEAT),1)
# NB: '\#' escapes make's comment char inside the variable value; the shell
# ultimately sees a literal '#'.
UBUNTU_HEARTBEAT_WRAP := echo "=== Starting build with heartbeat monitoring ==="; \
	(while true; do echo "\#"; sleep 10m; done) & HB_PID=$$!; \
	trap "kill $$HB_PID 2>/dev/null || true; echo '=== Heartbeat stopped ==='" EXIT;
endif
