# The nvidia user-space driver in the layout Games on Whales expects in its
# "nvidia-driver-vol" Docker volume (lib, lib32, share/{vulkan,glvnd,egl}).
#
# Upstream fills that volume with nvidia's installer in a container
# (gow: images/nvidia-driver/Dockerfile). This runs the same installer, with
# the same flags, in a build VM. The result follows the host's driver
# package, so it cannot go stale after a driver update.
#
# Needs KVM on the machine that builds it.
{
  stdenv,
  vmTools,
  coreutils,
  glibc,
  gnugrep,
  kmod,
  libglvnd,
  pkg-config,
  util-linux,
  zstd,
  # e.g. config.hardware.nvidia.package
  nvidiaPackage,
}:
vmTools.runInLinuxVM (
  stdenv.mkDerivation {
    name = "wolf-nvidia-driver-${nvidiaPackage.version}";

    nativeBuildInputs = [
      kmod
      libglvnd
      pkg-config
      util-linux
      zstd
    ];

    # The libraries are loaded inside the containers, with their glibc.
    dontPatchELF = true;
    dontStrip = true;

    # / and /tmp of the VM are tmpfs, and the installer unpacks itself there.
    memSize = 8192;

    buildCommand = ''
      # The installer expects an FHS system.
      mkdir -p /lib64 /var/log /bin /sbin /usr/bin
      ln -s ${glibc}/lib/ld-linux-x86-64.so.2 /lib64/ld-linux-x86-64.so.2
      ln -s ${glibc.bin}/bin/ldconfig /sbin/ldconfig
      ln -s ${coreutils}/bin/tail /usr/bin/tail
      ln -s ${gnugrep}/bin/grep /bin/grep
      ln -s ${util-linux}/bin/dmesg /bin/dmesg
      ln -s ${kmod}/bin/modprobe /sbin/modprobe
      ln -s ${kmod}/bin/lsmod /sbin/lsmod
      ln -s ${kmod}/bin/rmmod /sbin/rmmod
      ln -s ${kmod}/bin/depmod /sbin/depmod

      # Same flags as the upstream Dockerfile, with /usr/nvidia -> $out.
      sh ${nvidiaPackage.src} --silent -z \
        --skip-depmod --skip-module-unload \
        --no-nvidia-modprobe --no-kernel-modules --no-kernel-module-source \
        --opengl-prefix=$out --wine-prefix=$out --utility-prefix=$out \
        --utility-libdir=lib --compat32-prefix=$out --compat32-libdir=lib32 \
        --egl-external-platform-config-path=$out/share/egl/egl_external_platform.d \
        --glvnd-egl-config-path=$out/share/glvnd/egl_vendor.d \
        --no-distro-scripts

      install -Dm644 -t $out/share/vulkan/icd.d /etc/vulkan/icd.d/nvidia_icd.json

      if [ ! -e $out/lib/libcuda.so ]; then
        echo "nvidia installer did not install into $out/lib" >&2
        ls -la $out $out/lib >&2 || true
        exit 1
      fi

      # Makes the symlinks relative: the directory is mounted at /usr/nvidia.
      fixupPhase
    '';
  }
)
