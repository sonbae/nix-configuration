# OpenSSH client (ssh, scp, sftp, ssh-agent, ssh-keygen) and server (sshd).
#
# nixpkgs doesn't ship 10.7 yet, so this builds its openssh package from the
# upstream 10.7 source. Once nixpkgs has 10.7 or newer, drop the override and
# use plain `pkgs.openssh`.
#
# Upstream mistakenly labelled the portable 10.7 release "10.7p2". The p1 and
# p2 tarballs are identical, and the binaries report 10.7p2.
#
# This only installs the programs. home-manager runs as your user, so it
# doesn't start sshd or manage anything under /etc/ssh.
{ pkgs, ... }:

let
  # Kerberos support adds GSSAPI, which Ubuntu's /etc/ssh/ssh_config turns on.
  # Without it, every ssh run warns about an unsupported option.
  withKerberos = pkgs.openssh.override { withKerberos = true; };

  openssh = withKerberos.overrideAttrs (final: _: {
    version = "10.7p2";
    src = pkgs.fetchurl {
      url = "mirror://openbsd/OpenSSH/portable/openssh-${final.version}.tar.gz";
      hash = "sha256-FvkQB64LlzC6+qLV8uzwheA+gV0sQoPDJbS/uyDRJGA=";
    };
  });
in
{
  home.packages = [ openssh ];
}
