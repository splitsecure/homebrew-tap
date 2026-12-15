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
  version "0.1.3"
  sha256 "1a57ee04e9b3b92fbc5dc6a4d59bb387ffdc61def81ab58c9778176c3624dc8f"

  url "https://packages.splitsecure.com/macos/splitsecure-#{version}.pkg"
  name "SplitSecure"
  desc "Command-line tool and daemon for SplitSecure vaults"
  homepage "https://splitsecure.com/"

  livecheck do
    url "https://packages.splitsecure.com/LATEST"
    regex(/^(\d+(?:\.\d+)+)$/i)
  end

  depends_on macos: :monterey

  pkg "splitsecure-#{version}.pkg"

  uninstall launchctl: [
              "com.splitsecure.s2",
              "com.splitsecure.s2.machine",
              "com.splitsecure.s2.user",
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
