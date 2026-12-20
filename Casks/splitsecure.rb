# The Homebrew cask of SplitSecure, for the tap splitsecure/homebrew-tap. The
# release workflow (.github/workflows/release-s2.yml) fills in the
# @@...@@ fields with scripts/render-splitsecure-cask.sh, and pushes the
# result to the tap as Casks/splitsecure.rb.
#
# The cask installs the signed, notarized and stapled pkg, which will hold the
# desktop app too, so the token names the product. The pkg's postinstall sets
# up the launchd jobs. The uninstall, which brew upgrade also runs, removes
# the jobs, then s2 pkg uninstall removes them for every other user too,
# with the binary and its link, and keeps the state. pkgutil then forgets
# what is left of the package. The script runs through /bin/sh and skips a
# binary that a manual `sudo s2 pkg uninstall` already removed: Homebrew
# fails an uninstall whose script executable is missing.
cask "splitsecure" do
  version "0.2.1"
  sha256 "02289ac6164f0323c6c0fd088739ecb169e9e8bdaaf54903f3a680f9c0a671ab"

  url "https://packages.splitsecure.com/macos/splitsecure-0.2.1.pkg"
  name "SplitSecure"
  desc "Command-line tool and daemon for SplitSecure vaults"
  homepage "https://splitsecure.com/"

  depends_on macos: :ventura

  pkg "splitsecure-#{version}.pkg"

  uninstall launchctl: [
              "com.splitsecure.daemon",
              "com.splitsecure.daemon.machine",
              "com.splitsecure.daemon.user",
            ],
            script:    {
              executable:   "/bin/sh",
              args:         [
                "-c",
                "[ ! -x /Library/SplitSecure/bin/s2 ] || exec /Library/SplitSecure/bin/s2 pkg uninstall",
              ],
              must_succeed: false,
              sudo:         true,
            },
            pkgutil:   "com.splitsecure.pkg.*"

  zap delete: [
        "/Library/Application Support/SplitSecure/s2",
        "/Library/Logs/SplitSecure",
      ],
      trash:  "~/.s2"
end
